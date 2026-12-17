
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/match.sh


shelduck import ../../src/shelduck.sh
shelduck import ../../src/init.sh

test_1() {
	unset x
shelduck get var:shelduck_base_url var:x

	bobshell_str_match "$x" '*/shelduck/test/runtime'
	assert_ok bobshell_result_check

	shelduck get "$x"/../test_get/include1.txt var:x
	assert_equals 'hello
' "$x"
}

test_2() {
	unset x
	shelduck get var:shelduck_base_url var:x

	bobshell_str_match "$x" '*/shelduck'
	assert_ok bobshell_result_check

	shelduck get "$x"/test/test_get/include1.txt var:x
	assert_equals 'hello
' "$x"

}
