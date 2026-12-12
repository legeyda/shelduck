
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh


shelduck import ../src/util.sh

test_1() {
	a=1
	unset b
	c=2
	shelduck_preserve a b -- eval 'a=3; b=4; c=5'

	assert_equals 1 "$a"
	assert_unset b
	assert_equals 5 "$c"
}
