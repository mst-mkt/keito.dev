import gleam/http.{Get, Head, Options}
import gleam/http/request.{type Request}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import server/failure.{type Failure, Forbidden}

pub fn protect(
  req: Request(Body),
  handle: fn() -> Promise(Result(value, Failure)),
) -> Promise(Result(value, Failure)) {
  case req.method, is_same_origin(req) {
    Get, _ | Head, _ | Options, _ | _, True -> handle()
    _, False -> promise.resolve(Error(Forbidden))
  }
}

fn is_same_origin(req: Request(Body)) -> Bool {
  case request.get_header(req, "origin"), request.get_header(req, "host") {
    Ok("https://" <> origin), Ok(host) | Ok("http://" <> origin), Ok(host) ->
      origin == host
    Ok(_), _ -> False
    Error(_), _ -> True
  }
}
