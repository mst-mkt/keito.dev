import features/links/link.{Draft}
import features/links/submission

pub fn draft_reads_form_fields_test() {
  let fields = [#("url", "https://github.com"), #("id", "github")]

  let draft = submission.draft(fields)

  assert draft == Draft(id: "github", name: "", url: "https://github.com")
}
