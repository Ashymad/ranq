unit module parse;

use tok;
use tacky;

class UnexpectedToken is Exception {
    has Str $.expected;
    has Str $.found;

    method message() {
        "Expected $.expected, but found $.found"
    }
}

class MalformedExpresion is Exception {
    has Str $.tok;

    method message() {
	"Malformed expression at $.tok"
    }
}

role Node  {
    #method tacky { ... }
    method parse { ... }
}

class Constant {...};
class Unop {...};

class Expression does Node {
    method parse($parser) {
	given $parser.peek.type {
	    when t_const {
		return Constant.parse($parser);
	    }
	    when $_ == t_minus or $_ == t_tilde {
		return Unop.parse($parser);
	    }
	    when t_paren_l {
		$parser.next;
		my $inner = Expression.parse($parser);
		$parser.expect(t_paren_r);
		return $inner;
	    }
	    default {
		MalformedExpresion.new(
		    tok => .Str,
		).throw;
	    }
	}
    }
}

class Constant is Expression {
    has Int $.integer;
    
    method Str() {
        "Constant( $.integer )"
    }

    method parse($parser) {
        return Constant.new(integer => $parser.expect(t_const).Int);
    }
}

class Unop is Expression {
    has TokenType $.op;
    has Expression $.expr;

    method Str() {
	"Unop( op=$.op, expr=$.expr )"
    }

    method parse($parser) {
	return self.new(
	    op => $parser.match(t_minus, t_tilde).type,
	    expr => Expression.parse($parser)
	);
    }
}

class Return does Node {
    has Expression $.expr;
    
    method Str() {
        return "Return( $.expr )"
    }

    method parse($parser) {
        $parser.expect(t_return);

        my $epxr = Expression.parse($parser);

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

    method expect(+@expected) {
	with self.match(@expected) {
	    return .lexeme;
	} else {
	    UnexpectedToken.new(
		expected => @expected.Str,
		found => self.peek.type.Str
	    ).throw;
	}
    }

    method parse(@tokens) {
        return Program.parse(Parser.new(tokens => @tokens));
    }
}
