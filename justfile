default:
    @just --list

build-feather:
    bash scripts/build-app.sh

build-and-open-feather:
    bash scripts/build-app.sh --open

build-and-install-feather:
    bash scripts/build-app.sh --install

lint-feather:
    bash scripts/lint.sh

lint-feather-unused-symbols:
    bash scripts/check-unused-symbols.sh

test-feather *test_filters:
    bash scripts/test.sh {{ test_filters }}

lint-and-test-feather *test_filters:
    bash scripts/check.sh {{ test_filters }}
