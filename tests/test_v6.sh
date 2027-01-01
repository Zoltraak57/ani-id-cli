# ani-id-cli-v6 tests: sokuja.uk parsers, mirror selection and update.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v6

_fixtures="fixtures"

assert_eq "6.0.0" "$version_number" "v6 version is 6.0.0"
assert_eq "https://x7.sokuja.uk" "$base_url" "v6 defaults to sokuja base URL"
