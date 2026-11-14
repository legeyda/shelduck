
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/quote.sh


shelduck get ./include1.txt var:x

shelduck get ./include2.txt var:y
x="$x$y"

shelduck get ./include1.txt var:y
x="$x$y"

bobshell_str_quote "$x"
printf %s "$bobshell_result_1"
