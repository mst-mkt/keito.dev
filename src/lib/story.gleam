import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/pair
import gleam/result
import lustre/element.{type Element}

pub opaque type Story {
  Story(name: String, args: Args(Element(Nil)), isolated: Bool)
}

pub opaque type Args(a) {
  Args(run: fn(Dict(String, String)) -> #(a, List(Control)))
}

pub type Control {
  Text(name: String, value: String)
  Number(name: String, value: Int)
  Bool(name: String, value: Bool)
  Select(name: String, value: String, options: List(String))
}

pub fn new(name: String, args: Args(Element(msg))) -> Story {
  let args = {
    use query <- Args
    let #(rendered, controls) = args.run(query)

    #(element.map(rendered, fn(_) { Nil }), controls)
  }

  Story(name:, args:, isolated: False)
}

pub fn isolated(story: Story) -> Story {
  Story(..story, isolated: True)
}

pub fn render(value: a) -> Args(a) {
  Args(fn(_) { #(value, []) })
}

pub fn text(
  name: String,
  default: String,
  next: fn(String) -> Args(a),
) -> Args(a) {
  use query <- add_control(next)
  let value = dict.get(query, name) |> result.unwrap(default)

  #(value, Text(name:, value:))
}

pub fn number(name: String, default: Int, next: fn(Int) -> Args(a)) -> Args(a) {
  use query <- add_control(next)
  let value =
    dict.get(query, name)
    |> result.try(int.parse)
    |> result.unwrap(default)

  #(value, Number(name:, value:))
}

pub fn bool(name: String, default: Bool, next: fn(Bool) -> Args(a)) -> Args(a) {
  use query <- add_control(next)
  let value = case dict.get(query, name) {
    Ok(value) -> value == "true"
    Error(Nil) -> default
  }

  #(value, Bool(name:, value:))
}

pub fn select(
  name: String,
  default: value,
  options: List(#(String, value)),
  next: fn(value) -> Args(a),
) -> Args(a) {
  use query <- add_control(next)
  let value =
    dict.get(query, name)
    |> result.try(list.key_find(options, _))
    |> result.unwrap(default)
  let label =
    list.find(options, fn(choice) { choice.1 == value })
    |> result.map(pair.first)
    |> result.unwrap("")
  let labels = list.map(options, pair.first)

  #(value, Select(name:, value: label, options: labels))
}

pub fn optional(
  name: String,
  default: Option(value),
  otherwise fallback: value,
  control control: fn(String, value, fn(value) -> Args(a)) -> Args(a),
  next next: fn(Option(value)) -> Args(a),
) -> Args(a) {
  use present <- bool(name, option.is_some(default))
  use value <- control(name <> "_value", option.unwrap(default, fallback))

  next(case present {
    True -> Some(value)
    False -> None
  })
}

pub fn name(story: Story) -> String {
  story.name
}

pub fn is_isolated(story: Story) -> Bool {
  story.isolated
}

pub fn run(
  story: Story,
  query: List(#(String, String)),
) -> #(Element(Nil), List(Control)) {
  story.args.run(dict.from_list(query))
}

fn add_control(
  next: fn(value) -> Args(a),
  read: fn(Dict(String, String)) -> #(value, Control),
) -> Args(a) {
  use query <- Args
  let #(value, control) = read(query)
  let #(result, controls) = next(value).run(query)

  #(result, [control, ..controls])
}
