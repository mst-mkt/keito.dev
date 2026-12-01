import lib/qr

pub fn blocks_pack_two_rows_into_one_line_test() {
  let modules = [
    [True, True, False, False],
    [True, False, True, False],
    [True, False, False, True],
  ]

  let result = qr.blocks(modules)

  assert result == ["█▀▄ ", "▀  ▀"]
}

pub fn path_draws_only_dark_modules_test() {
  let modules = [[True, False], [False, True]]

  let result = qr.path(modules)

  assert result == "M0 0h1v1h-1zM1 1h1v1h-1z"
}
