import gleam/list
import gleam/result
import gleam/string
import lib/story.{type Story}

pub type Module =
  #(String, List(Story))

pub type Page {
  Docs(module: String, stories: List(Story))
  Show(module: String, story: Story)
  Canvas(story: Story)
}

pub fn resolve(
  modules: List(Module),
  segments: List(String),
) -> Result(Page, Nil) {
  let module = string.join(segments, "/")

  case list.key_find(modules, module), list.reverse(segments) {
    Ok(stories), _ -> Ok(Docs(module:, stories:))
    Error(_), ["canvas", story_name, ..rest] ->
      find(modules, list.reverse(rest), story_name)
      |> result.map(fn(found) { Canvas(story: found.1) })
    Error(_), [story_name, ..rest] ->
      find(modules, list.reverse(rest), story_name)
      |> result.map(fn(found) { Show(module: found.0, story: found.1) })
    Error(_), [] -> Error(Nil)
  }
}

fn find(
  modules: List(Module),
  segments: List(String),
  story_name: String,
) -> Result(#(String, Story), Nil) {
  let module = string.join(segments, "/")
  use stories <- result.try(list.key_find(modules, module))
  use entry <- result.map(
    list.find(stories, fn(entry) { story.name(entry) == story_name }),
  )

  #(module, entry)
}

pub fn docs_path(module: String) -> String {
  "/story/" <> module
}

pub fn story_path(module: String, entry: Story) -> String {
  docs_path(module) <> "/" <> story.name(entry)
}
