import re
import subprocess
import sys
import tokenize
from pathlib import Path

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent

OPTIONAL_SEQUENCE_DASH = r"(?:-\s+)?"
ACTION_REFERENCE = r"\S+"
FULL_LENGTH_COMMIT_SHA = r"[0-9a-f]{40}"
VERSION_COMMENT = r"#\s*v\S+"

USES_LINE_PINNED_TO_SHA_WITH_VERSION_COMMENT = re.compile(
    rf"^\s*{OPTIONAL_SEQUENCE_DASH}uses:\s+{ACTION_REFERENCE}@{FULL_LENGTH_COMMIT_SHA}"
    rf"\s+{VERSION_COMMENT}\s*$"
)
SINGLE_OR_DOUBLE_QUOTED_SCALAR = re.compile(r"'[^']*'|\"[^\"]*\"")
KEY_ENDING_IN_A_BLOCK_SCALAR_INDICATOR = re.compile(r":\s*[|>][-+]?\d*\s*$")
HASH_AT_LINE_START_OR_AFTER_WHITESPACE = re.compile(r"(?:^|\s)#")

ONLY_VERSION_COMMENTS_ALLOWED = "only an action version comment is allowed in this file"
NO_COMMENTS_ALLOWED = "Python files may not carry comments"
UNREADABLE_PYTHON_SOURCE = "could not be tokenized, so its comments cannot be checked"


def yaml_files_under_comment_policy():
    workflow_directory = REPOSITORY_ROOT / ".github" / "workflows"
    dependabot_configuration = REPOSITORY_ROOT / ".github" / "dependabot.yml"
    policed_files = []
    if dependabot_configuration.exists():
        policed_files.append(dependabot_configuration)
    policed_files.extend(sorted(workflow_directory.glob("*.yml")))
    policed_files.extend(sorted(workflow_directory.glob("*.yaml")))
    return policed_files


def tracked_python_files():
    listing = subprocess.run(
        ["git", "ls-files", "-z", "*.py"],
        cwd=REPOSITORY_ROOT,
        capture_output=True,
        text=True,
        check=True,
    )
    return [REPOSITORY_ROOT / name for name in listing.stdout.split("\0") if name]


def line_is_blank(line):
    return not line.strip()


def indentation_width(line):
    return len(line) - len(line.lstrip())


def line_introduces_a_block_scalar(line):
    return KEY_ENDING_IN_A_BLOCK_SCALAR_INDICATOR.search(line) is not None


def without_quoted_scalars(line):
    return SINGLE_OR_DOUBLE_QUOTED_SCALAR.sub("", line)


def line_carries_a_yaml_comment(line):
    return HASH_AT_LINE_START_OR_AFTER_WHITESPACE.search(without_quoted_scalars(line)) is not None


def line_is_an_action_version_comment(line):
    return USES_LINE_PINNED_TO_SHA_WITH_VERSION_COMMENT.match(line) is not None


def yaml_lines_outside_block_scalar_bodies(yaml_path):
    enclosing_block_scalar_indentation = None
    for line_number, line in enumerate(yaml_path.read_text().splitlines(), start=1):
        if line_is_blank(line):
            continue
        if enclosing_block_scalar_indentation is not None:
            if indentation_width(line) > enclosing_block_scalar_indentation:
                continue
            enclosing_block_scalar_indentation = None
        if line_introduces_a_block_scalar(line):
            enclosing_block_scalar_indentation = indentation_width(line)
            continue
        yield line_number, line


def disallowed_yaml_comments(yaml_path):
    return [
        (line_number, line.strip(), ONLY_VERSION_COMMENTS_ALLOWED)
        for line_number, line in yaml_lines_outside_block_scalar_bodies(yaml_path)
        if line_carries_a_yaml_comment(line) and not line_is_an_action_version_comment(line)
    ]


def python_comments(python_path):
    try:
        with tokenize.open(python_path) as source_file:
            return [
                (token.start[0], token.line.strip(), NO_COMMENTS_ALLOWED)
                for token in tokenize.generate_tokens(source_file.readline)
                if token.type == tokenize.COMMENT
            ]
    except (tokenize.TokenError, SyntaxError, UnicodeDecodeError) as failure:
        return [(1, str(failure), UNREADABLE_PYTHON_SOURCE)]


def collect_findings():
    findings = []
    for yaml_path in yaml_files_under_comment_policy():
        for line_number, text, reason in disallowed_yaml_comments(yaml_path):
            findings.append((yaml_path, line_number, text, reason))
    for python_path in tracked_python_files():
        for line_number, text, reason in python_comments(python_path):
            findings.append((python_path, line_number, text, reason))
    return findings


def main():
    findings = collect_findings()
    for path, line_number, text, reason in findings:
        print(f"{path.relative_to(REPOSITORY_ROOT)}:{line_number}: {reason}", file=sys.stderr)
        print(f"  {text}", file=sys.stderr)
    if findings:
        print(f"error: found {len(findings)} disallowed comment(s)", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
