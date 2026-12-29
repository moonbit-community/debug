///|
#derive(Eq)
struct Person {
  name : String
  age : Int32
}

///|
pub impl Debug for Person with fn debug(self) {
  @repr.Repr::record({
    "name": @debug.debug(self.name),
    "age": @debug.debug(self.age),
  })
}

///|
#derive(Eq)
enum Expr {
  Lit(Int32)
  Var(String)
  Add(left~ : Expr, right~ : Expr)
}

///|
pub impl Debug for Expr with fn debug(self) {
  match self {
    Lit(n) => Repr::ctor("Lit", [(None, @debug.debug(n))])
    Var(s) => Repr::ctor("Var", [(None, @debug.debug(s))])
    Add(left~, right~) =>
      Repr::ctor("Add", [
        (Some("left"), @debug.debug(left)),
        (Some("right"), @debug.debug(right)),
      ])
  }
}

///|
test "custom struct pretty_print" {
  let p : Person = { name: "Alice", age: 42, }
  inspect(
    @debug.pretty_print(p),
    content=(
      #|{ name: "Alice", age: 42 }
    ),
  )
}

///|
test "custom enum pretty_print and prune" {
  let expr : Expr = Add(left=Add(left=Lit(1), right=Var("x")), right=Lit(2))
  inspect(
    @debug.pretty_print(expr),
    content="Add(left=Add(left=Lit(1), right=Var(\"x\")), right=Lit(2))",
  )
  inspect(
    @debug.pretty_print(
      expr,
      max_depth=2,
      compact_threshold=100,
      use_ansi=false,
    ),
    content="Add(left=Add(left=..., right=...), right=Lit(2))",
  )
}

///|
test "custom enum diff (no ansi)" {
  let x : Expr = Add(left=Lit(1), right=Var("x"))
  let y : Expr = Add(left=Lit(1), right=Var("y"))
  inspect(
    @debug.pretty_print_diff(
      x,
      y,
      max_depth=6,
      compact_threshold=100,
      use_ansi=false,
    ),
    content="Add(left=Lit(1), right=Var(-\"x\" +\"y\"))",
  )
}
