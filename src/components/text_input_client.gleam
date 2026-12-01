import components/text_input
import gleam/result
import plinth/browser/document
import plinth/browser/element.{type Element}

pub fn validate_on_blur(
  name: String,
  validate: fn(String) -> Result(value, String),
) -> Nil {
  let _ = {
    use input <- result.try(document.get_element_by_id(text_input.id(name)))
    use error <- result.map(
      document.get_element_by_id(text_input.error_id(name)),
    )

    let _ =
      element.add_event_listener(input, "blur", fn(_) {
        check(input, error, validate)
      })
    element.add_event_listener(input, "input", fn(_) {
      case element.get_attribute(input, "aria-invalid") {
        Ok("true") -> check(input, error, validate)
        _ -> Nil
      }
    })
  }
  Nil
}

fn check(
  input: Element,
  error: Element,
  validate: fn(String) -> Result(value, String),
) -> Nil {
  let validated = validate(result.unwrap(element.value(input), ""))

  element.set_text_content(error, result.unwrap_error(validated, ""))
  element.set_attribute(input, "aria-invalid", case validated {
    Ok(_) -> "false"
    Error(_) -> "true"
  })
}
