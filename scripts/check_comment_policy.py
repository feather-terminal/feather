import re
import subprocess
import sys
import tokenize
from pathlib import Path

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent

ACTION_VERSION_COMMENT = re.compile(r"^\s*(?:-\s+)?uses:\s+\S+@[0-9a-f]{40}\s+#\s*v\S+\s*$")
QUOTED_SCALAR_SPAN = re.compile(r"'[^']*'|\"[^\"]*\"")
BLOCK_SCALAR_HEADER = re.compile(r":\s*[|>][-+]?\d*\s*$")
YAML_COMMENT_START = re.compile(r"(?:^|\s)#")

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


def disallowed_yaml_comments(yaml_path):
    findings = []
    enclosing_block_scalar_indentation = None
    for line_number, line in enumerate(yaml_path.read_text().splitlines(), start=1):
        if not line.strip():
            continue
        indentation = len(line) - len(line.lstrip())
        if enclosing_block_scalar_indentation is not None:
            if indentation > enclosing_block_scalar_indentation:
                continue
            enclosing_block_scalar_indentation = None
        if BLOCK_SCALAR_HEADER.search(line):
            enclosing_block_scalar_indentation = indentation
            continue
        if not YAML_COMMENT_START.search(QUOTED_SCALAR_SPAN.sub("", line)):
            continue
        if ACTION_VERSION_COMMENT.match(line):
            continue
        findings.append((line_number, line.strip(), ONLY_VERSION_COMMENTS_ALLOWED))
    return findings


def python_comments(python_path):
    findings = []
    try:
        with tokenize.open(python_path) as source_file:
            for token in tokenize.generate_tokens(source_file.readline):
                if token.type == tokenize.COMMENT:
                    findings.append((token.start[0], token.line.strip(), NO_COMMENTS_ALLOWED))
    except (tokenize.TokenError, SyntaxError, UnicodeDecodeError) as failure:
        findings.append((1, str(failure), UNREADABLE_PYTHON_SOURCE))
    return findings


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
