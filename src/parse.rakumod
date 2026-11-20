unit module parse;

use tok;
use asm;

class UnexpectedToken is Exception {
    has Str $.expected;
    has Str $.found;

    method message() {
        "Expected $.expected, but found $.found"
    }
}

role Node  {
    #method tacky { ... }
    method Str { ... }
    method parse { ... }
}

role Expression does Node {
    sub parse($parser) {
	given $parser.peek.type {
	    when t_minus
	}
    }
}

class Constant does Expression {
    has Int $.integer;
    
    method Str() {
        "Constant( $.integer )"
    }

    method parse($parser) {
        return Constant.new(integer => $parser.expect(t_const).Int);
    }
}

class Unop does Expression {
    has TokenType $.op;
    has Expression $.expr;

    method Str() {
	"Unop( op=$.op, expr=$.expr )"
    }

    method parse($parser) {
	when $parser.match(t_const) {
	    return Constant.parse($parser);
	} orwhen $parser.match(t_minus, t_tilde) {

	} orwhen $parser.match(t_
    }
}

class Return does Node {
    has Expression $.expr;
    
    method Str() {
        return "Return( $.expr )"
    }

    method parse($parser) {
        $parser.expect(t_return);

        my $epxr = Expression::parse($parser);

        $parser.expect(t_semicolon);

        return self.new(expr => $epxr);
    }

}


class Function does Node {
    has Str $.name;
    has Return $.body;

    method Str() {
        return "Function( name=\"$.name\", body=$.body )"
    }

    method parse($parser) {
        $parser.expect(t_int);
        my $name = $parser.expect(t_ident);

        $parser.expect(t_paren_l);
        $parser.expect(t_void);
        $parser.expect(t_paren_r);
        $parser.expect(t_brace_l);

        my $ret = Return.parse($parser);
        $parser.expect(t_brace_r);

        return self.new(name => $name, body => $ret);
    }
}

class Program does Node {
    has Function $.function;

    method Str() {
        return "Program( $.function )"
    }

    method parse($parser) {
        my $fun = Function.parse($parser);
        $parser.expect(t_eof);
        return self.new(function => $fun);
    }
}

class Parser is export {
    has @.tokens is required;
    has $!idx = 0;

    method next() {
	return @.tokens[$!idx++];
    }

    method peek() {
	return @.tokens[$!idx];
    }

    method match(+@expected) {
	my $peek = self.peek;
	for @expected -> $expected {
	    if $peek.type == $expected {
		$!idx++;
		return $peek;
	    }
	}
    }

    method expect(TokenType $expected) {
	with self.match($expected) {
	    return .lexeme;
	} else {
	    UnexpectedToken.new(
		expected => $expected.Str,
		found => self.peek.type.Str
	    ).throw;
	}
    }

    method parse(@tokens) {
        return Program.parse(Parser.new(tokens => @tokens));
    }
}
