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
HEREDOC_DELIMITER_DECLARATION = re.compile(r"<<(?!<)-?\s*[\"']?(\w+)[\"']?")
JUST_FILE_NAMES = frozenset({"justfile", "Justfile", ".justfile"})
JUST_FILE_SUFFIX = ".just"

ONLY_VERSION_COMMENTS_ALLOWED = "only an action version comment is allowed in this file"
NO_COMMENTS_ALLOWED = "Python files may not carry comments"
ONLY_A_SHEBANG_ALLOWED = "shell files may carry no comment other than a leading shebang"
ONLY_A_RECIPE_SHEBANG_ALLOWED = "just files may carry no comment other than a recipe shebang"
UNREADABLE_PYTHON_SOURCE = "could not be tokenized, so its comments cannot be checked"


def version_controlled_files_matching(*patterns):
    listing = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", *patterns],
        cwd=REPOSITORY_ROOT,
        capture_output=True,
        text=True,
        check=True,
    )
    return sorted({REPOSITORY_ROOT / name for name in listing.stdout.split("\0") if name})


def yaml_files_under_comment_policy():
    return version_controlled_files_matching("*.yml", "*.yaml")


def python_files_under_comment_policy():
    return version_controlled_files_matching("*.py")


def shell_files_under_comment_policy():
    return version_controlled_files_matching("*.sh", "*.bash")


def just_files_under_comment_policy():
    candidates = version_controlled_files_matching(
        "*justfile", "*Justfile", f"*{JUST_FILE_SUFFIX}"
    )
    return [
        path
        for path in candidates
        if path.name in JUST_FILE_NAMES or path.suffix == JUST_FILE_SUFFIX
    ]


def line_is_blank(line):
    return not line.strip()


def indentation_width(line):
    return len(line) - len(line.lstrip())


def line_introduces_a_block_scalar(line):
    return KEY_ENDING_IN_A_BLOCK_SCALAR_INDICATOR.search(line) is not None


def without_quoted_scalars(line):
    return SINGLE_OR_DOUBLE_QUOTED_SCALAR.sub("", line)


def line_carries_a_hash_comment(line):
    return HASH_AT_LINE_START_OR_AFTER_WHITESPACE.search(without_quoted_scalars(line)) is not None


def line_is_a_shebang(line):
    return line.startswith("#!")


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
        if line_carries_a_hash_comment(line) and not line_is_an_action_version_comment(line)
    ]


def shell_lines_outside_heredoc_bodies(shell_path):
    awaited_heredoc_delimiter = None
    for line_number, line in enumerate(shell_path.read_text().splitlines(), start=1):
        if awaited_heredoc_delimiter is not None:
            if line.strip() == awaited_heredoc_delimiter:
                awaited_heredoc_delimiter = None
            continue
        declaration = HEREDOC_DELIMITER_DECLARATION.search(line)
        if declaration is not None:
            awaited_heredoc_delimiter = declaration.group(1)
        yield line_number, line


def disallowed_shell_comments(shell_path):
    return [
        (line_number, line.strip(), ONLY_A_SHEBANG_ALLOWED)
        for line_number, line in shell_lines_outside_heredoc_bodies(shell_path)
        if line_carries_a_hash_comment(line)
        and not (line_number == 1 and line_is_a_shebang(line))
    ]


def disallowed_just_comments(just_path):
    return [
        (line_number, line.strip(), ONLY_A_RECIPE_SHEBANG_ALLOWED)
        for line_number, line in enumerate(just_path.read_text().splitlines(), start=1)
        if line_carries_a_hash_comment(line) and not line_is_a_shebang(line.strip())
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
    for python_path in python_files_under_comment_policy():
        for line_number, text, reason in python_comments(python_path):
            findings.append((python_path, line_number, text, reason))
    for shell_path in shell_files_under_comment_policy():
        for line_number, text, reason in disallowed_shell_comments(shell_path):
            findings.append((shell_path, line_number, text, reason))
    for just_path in just_files_under_comment_policy():
        for line_number, text, reason in disallowed_just_comments(just_path):
            findings.append((just_path, line_number, text, reason))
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
