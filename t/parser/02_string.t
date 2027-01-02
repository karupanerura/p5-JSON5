use strict;
use utf8;
use Test::More 0.98;

use JSON5;
use JSON5::Parser;

my $parser = JSON5::Parser->new->allow_nonref->utf8;

is $parser->parse(q!"\\\\\\b\t\n\f\r\"\'\/\u5BFF\u53F8\U0001F363"!), "\x5C\x08\x09\x0A\x0C\x0D\x22\x27\x2F寿司🍣", 'value: '.q!"\\\\\\b\\t\\n\\f\\r\\"\\'\\/\\u5BFF\\u53F8\\U0001F36"!;
is $parser->parse(qq!"a\\\n  b\\\nc"!), "a  bc", 'value: '.q!"a\\\n  b\\\nc"!;

# JSON5 escapes: \xHH, \v and \0 (not followed by a digit)
is $parser->parse(q!"\x41\x7e"!), "A~", 'value: "\\x41\\x7e"';
is $parser->parse(q!"\v"!), "\x0B", 'value: "\\v"';
is $parser->parse(q!"a\0b"!), "a\x00b", 'value: "a\\0b"';
is $parser->parse(q!'\v\x41'!), "\x0BA", q!value: '\\v\\x41'!;

# an escaped backslash is never the start of another escape
is $parser->parse(q!"\\\\n"!), "\\n", 'value: "\\\\n" is a backslash and n';
is $parser->parse(q!"\\\\x41"!), "\\x41", 'value: "\\\\x41" is a backslash and x41';
is $parser->parse(q!"\\\\u0041"!), "\\u0041", 'value: "\\\\u0041" is a backslash and u0041';

eval { $parser->parse(qq!"a\n  b\nc"!) };
like $@, qr/^Syntax Error: line:1/, 'value: '.q!"a\n  b\nc"!.' should be syntax error';

done_testing;
