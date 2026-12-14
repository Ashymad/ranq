unit module tacky;

role Node {
}

role Value does Node {
}

class Constant does Value {
    has Int $.val;
}

class Variable does Value {
    has Str $.name;
}

role Instruction does Node {
}

class Return does Instruction {
    has Value $.val;
}

enum UnaryOperator is export <
    Complement
    Negate
>;

class Unary does Instruction {
    has UnaryOperator $.operator;
    has Value $.src;
    has Value $.dst;
}

class Function does Node {
    has Str $.name;
    has List @.instructions;
}

class Program does Node {
    has Function $.function;
}
