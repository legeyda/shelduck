
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh


shelduck import ../src/shelduck.sh
shelduck import ../src/init.sh

test_runtime() {
	x=$(shelduck run 'val:shelduck get ./test/test_get/include1.txt stdout:')
	assert_equals hello "$x"
}

test_compile() {
	x=$(shelduck build 'val:shelduck get ./test/test_get/include1.txt')
	x=$(sh -euc "$x")
	assert_equals hello "$x"
}
