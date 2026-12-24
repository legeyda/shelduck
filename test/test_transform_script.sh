
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh

. target/shelduck.sh

test_runtime() {
	unset _test_runtime
	shelduck get --transform=script - var:_test_runtime <<\EOF
printf %s hello
EOF
	assert_equals hello "$_test_runtime"
}

unset _test_compile
shelduck get --transform=script - var:_test_compile <<\EOF
printf %s hello2
EOF

test_compile() {
	assert_equals hello2 "$_test_compile"
}
