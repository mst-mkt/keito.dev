import features/blog/embed
import features/blog/images
import features/blog/markdown.{type Section}
import features/blog/markdown/inline.{Image}
import features/blog/post.{type Post}
import gleam/dict
import gleam/dynamic/decode
import gleam/fetch
import gleam/http/request
import gleam/http/response.{type Response, Response}
import gleam/javascript/promise.{type Promise}
import gleam/json
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import layouts/base
import lib/duration
import lustre/element
import platform/cloudflare/env
import platform/cloudflare/execution_context
import platform/cloudflare/kv
import platform/cloudflare/service
import server/context.{type Context}

pub fn list(context: Context) -> Promise(Result(List(Post), Nil)) {
  use index <- promise.map(fetch_file(context, "/index.json"))
  use index <- result.try(index)

  json.parse(index.body, decode.list(post.decoder()))
  |> result.replace_error(Nil)
}

pub fn get(context: Context, slug: String) -> Promise(Result(Post, Nil)) {
  use posts <- promise.map(list(context))
  use posts <- result.try(posts)

  list.find(posts, fn(post) { post.slug == slug })
}

pub fn source(context: Context, slug: String) -> Promise(Result(String, Nil)) {
  let sizes = images.sizes(context, slug)
  use found <- promise.try_await(fetch_file(context, markdown_file(slug)))
  use sizes <- promise.map(sizes)
  let paths = result.map(sizes, dict.keys) |> result.unwrap([])

  Ok(
    markdown.replace_images(found.body, paths, fn(path) {
      base.origin <> post.image_url(slug, path)
    }),
  )
}

pub type Article {
  Article(content: String, sections: List(Section))
}

pub fn article(
  context: Context,
  slug: String,
) -> Promise(Result(Article, Nil)) {
  use found <- promise.try_await(fetch_file(context, markdown_file(slug)))
  let content = case response.get_header(found, "etag") {
    Ok(etag) ->
      render_cached(context, "post:" <> slug <> ":" <> etag, slug, found.body)
    Error(Nil) -> render(context, slug, found.body) |> promise.map(unwrap)
  }
  use content <- promise.map(content)

  Ok(Article(content:, sections: markdown.sections(found.body)))
}

fn render_cached(
  context: Context,
  key: String,
  slug: String,
  source: String,
) -> Promise(String) {
  let namespace = env.post_cache(context.env)
  use cached <- promise.await(
    kv.get(namespace, key) |> promise.rescue(fn(_) { Error(Nil) }),
  )

  case cached {
    Ok(#(content, _)) -> promise.resolve(content)
    Error(Nil) -> {
      use rendered <- promise.map(render(context, slug, source))

      case rendered {
        Ok(content) ->
          kv.put(namespace, key, content, [], ttl: Some(duration.days(1)))
          |> execution_context.wait_until(context.ctx, _)
        Error(_) -> Nil
      }

      unwrap(rendered)
    }
  }
}

fn render(
  context: Context,
  slug: String,
  source: String,
) -> Promise(Result(String, String)) {
  let sizes = images.sizes(context, slug)
  let embeds = markdown.embeds(source)
  use viewed <- promise.await(
    list.map(embeds, embed.try_view(context, _)) |> promise.await_list,
  )
  let views = list.zip(embeds, list.map(viewed, unwrap))
  let embed_view = fn(embedded) {
    case list.key_find(views, embedded) {
      Ok(view) -> promise.resolve(view)
      Error(Nil) -> embed.view(context, embedded)
    }
  }
  use sizes <- promise.await(sizes)
  let image = fn(src) {
    let url = post.image_url(slug, src)
    let size = option.from_result(result.try(sizes, dict.get(_, src)))
    let srcset = case env.local_posts(context.env), size {
      False, Some(size) -> Some(images.srcset(url, size))
      _, _ -> None
    }

    Image(src: url, size:, srcset:)
  }
  use elements <- promise.map(markdown.render(source, image, embed_view))
  let content = list.map(elements, element.to_string) |> string.concat

  case list.all(viewed, result.is_ok) && result.is_ok(sizes) {
    True -> Ok(content)
    False -> Error(content)
  }
}

fn unwrap(result: Result(a, a)) -> a {
  case result {
    Ok(value) | Error(value) -> value
  }
}

fn markdown_file(slug: String) -> String {
  "/" <> slug <> "/index.md"
}

fn fetch_file(
  context: Context,
  path: String,
) -> Promise(Result(Response(String), Nil)) {
  let req = request.new() |> request.set_host("posts") |> request.set_path(path)
  let sent =
    service.fetch(env.posts(context.env), fetch.to_fetch_request(req))
    |> promise.map(Ok)
    |> promise.rescue(fn(_) { Error(Nil) })
  use sent <- promise.try_await(sent)

  case fetch.from_fetch_response(sent) {
    Response(status: 200, ..) as found ->
      fetch.read_text_body(found)
      |> promise.map(result.replace_error(_, Nil))
    _ -> promise.resolve(Error(Nil))
  }
}
