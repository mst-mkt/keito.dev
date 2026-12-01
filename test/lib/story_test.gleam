import gleam/list
import gleam/option.{None, Some}
import lib/story.{Bool, Number, Select, Text}
import lustre/element

fn controls_story() -> story.Story {
  story.new("controls", {
    use _ <- story.text("label", "Button")
    use _ <- story.bool("disabled", True)
    use _ <- story.select("variant", 2, [#("primary", 1), #("ghost", 2)])

    story.render(element.none())
  })
}

fn values_story() -> story.Story {
  story.new("values", {
    use _ <- story.optional(
      "description",
      Some("Formatter"),
      otherwise: "",
      control: story.text,
    )
    use _ <- story.optional("rank", None, otherwise: 1, control: story.number)
    use _ <- story.number("stars", 128)

    story.render(element.none())
  })
}

pub fn controls_start_from_defaults_test() {
  let query = []

  let #(_, controls) = story.run(controls_story(), query)

  assert controls
    == [
      Text(name: "label", value: "Button"),
      Bool(name: "disabled", value: True),
      Select(name: "variant", value: "ghost", options: ["primary", "ghost"]),
    ]
}

pub fn query_overrides_defaults_test() {
  let query = [#("label", "Submit"), #("variant", "primary")]

  let #(_, controls) = story.run(controls_story(), query)

  assert list.contains(controls, Text(name: "label", value: "Submit"))
  assert list.contains(
    controls,
    Select(name: "variant", value: "primary", options: ["primary", "ghost"]),
  )
}

// A checked checkbox is submitted after its hidden "false" input.
pub fn checked_checkbox_reads_as_true_test() {
  let query = [#("disabled", "false"), #("disabled", "true")]

  let #(_, controls) = story.run(controls_story(), query)

  assert list.contains(controls, Bool(name: "disabled", value: True))
}

pub fn unchecked_checkbox_reads_as_false_test() {
  let query = [#("disabled", "false")]

  let #(_, controls) = story.run(controls_story(), query)

  assert list.contains(controls, Bool(name: "disabled", value: False))
}

pub fn unknown_select_option_falls_back_to_default_test() {
  let query = [#("variant", "danger")]

  let #(_, controls) = story.run(controls_story(), query)

  assert list.contains(
    controls,
    Select(name: "variant", value: "ghost", options: ["primary", "ghost"]),
  )
}

pub fn optional_with_default_value_starts_enabled_test() {
  let query = []

  let #(_, controls) = story.run(values_story(), query)

  assert list.contains(controls, Bool(name: "description", value: True))
  assert list.contains(
    controls,
    Text(name: "description_value", value: "Formatter"),
  )
}

pub fn optional_without_default_value_starts_disabled_test() {
  let query = []

  let #(_, controls) = story.run(values_story(), query)

  assert list.contains(controls, Bool(name: "rank", value: False))
  assert list.contains(controls, Number(name: "rank_value", value: 1))
}

pub fn optional_can_be_disabled_by_query_test() {
  let query = [#("description", "false")]

  let #(_, controls) = story.run(values_story(), query)

  assert list.contains(controls, Bool(name: "description", value: False))
}

pub fn number_is_read_from_query_test() {
  let query = [#("stars", "52300")]

  let #(_, controls) = story.run(values_story(), query)

  assert list.contains(controls, Number(name: "stars", value: 52_300))
}

pub fn invalid_number_falls_back_to_default_test() {
  let query = [#("stars", "many")]

  let #(_, controls) = story.run(values_story(), query)

  assert list.contains(controls, Number(name: "stars", value: 128))
}
