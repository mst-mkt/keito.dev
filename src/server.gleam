import features/uuid/uuid as uuid_feature
import gleam/bool
import gleam/http/request.{type Request}
import gleam/http/response.{type Response, Response}
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import platform/cloudflare/env.{type Env}
import routes
import routes/a6920af8_2f39_417b_b112_ced60f6d4ba7
import routes/admin/links/id/delete as delete_link
import routes/admin/links/id/edit as edit_link
import routes/admin/links/new as new_link
import routes/blog
import routes/blog/atom_xml
import routes/blog/slug as post
import routes/blog/slug/image as post_image
import routes/blog/slug/og_png as post_og_png
import routes/blog/slug_md as post_md
import routes/index
import routes/l/id as short_link
import routes/links
import routes/links/id as link
import routes/links/id/wallet as link_wallet
import routes/not_found
import routes/robots_txt
import routes/sitemap_xml
import routes/uuid
import routes/uuid/source as uuid_source
import routes/well_known/uuid as well_known_uuid
import routes/yarn
import server/context.{type Context, Context}
import server/csrf
import server/failure.{type Failure, NotFound}
import server/respond
import server/route

pub fn fetch(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
) -> Promise(JsResponse) {
  serve(js_request, env, ctx, handle)
}

pub fn serve(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
  handle: fn(Context) -> Promise(Result(Response(Body), Failure)),
) -> Promise(JsResponse) {
  let context =
    Context(request: workers.to_gleam_request(js_request), env:, ctx:)

  use handled <- promise.await(handle(context))
  use res <- promise.map(case handled {
    Ok(res) -> promise.resolve(res)
    Error(NotFound) -> not_found_page(context)
    Error(failure) -> promise.resolve(failure.to_response(failure))
  })

  workers.to_workers_response(res)
}

fn not_found_page(context: Context) -> Promise(Response(Body)) {
  let rendering = route.serve(not_found.route(), context.request, context, Nil)
  use rendered <- promise.map(rendering)

  case rendered {
    Ok(res) -> Response(..res, status: 404)
    Error(_) -> failure.to_response(NotFound)
  }
}

pub fn handle(context: Context) -> Promise(Result(Response(Body), Failure)) {
  let req = context.request
  use <- csrf.protect(req)
  use <- bool.lazy_guard(uuid_feature.is_host(req.host), fn() {
    promise.resolve(
      Ok(respond.redirect(
        302,
        to: routes.to_url(routes.A6920af82f39417bB112Ced60f6d4ba7),
      )),
    )
  })

  case routes.parse(request.path_segments(req)) {
    Ok(matched_route) -> dispatch(matched_route, req, context)
    Error(Nil) -> promise.resolve(Error(NotFound))
  }
}

fn dispatch(
  matched_route: routes.Route,
  req: Request(Body),
  context: Context,
) -> Promise(Result(Response(Body), Failure)) {
  case matched_route {
    routes.Index -> route.serve(index.route(), req, context, Nil)
    routes.Blog -> route.serve(blog.route(), req, context, Nil)
    routes.BlogAtomXml -> route.serve(atom_xml.route(), req, context, Nil)
    routes.BlogSlug(slug) -> route.serve(post.route(), req, context, slug)
    routes.BlogSlugMd(slug) -> route.serve(post_md.route(), req, context, slug)
    routes.BlogSlugOgPng(slug) ->
      route.serve(post_og_png.route(), req, context, slug)
    routes.BlogSlugImage(slug, image) ->
      route.serve(post_image.route(), req, context, #(slug, image))
    routes.Links -> route.serve(links.route(), req, context, Nil)
    routes.LinksId(id) -> route.serve(link.route(), req, context, id)
    routes.LinksIdWallet(id) ->
      route.serve(link_wallet.route(), req, context, id)
    routes.LId(id) -> route.serve(short_link.route(), req, context, id)
    routes.AdminLinksNew -> route.serve(new_link.route(), req, context, Nil)
    routes.AdminLinksIdEdit(id) ->
      route.serve(edit_link.route(), req, context, id)
    routes.AdminLinksIdDelete(id) ->
      route.serve(delete_link.route(), req, context, id)
    routes.A6920af82f39417bB112Ced60f6d4ba7 ->
      route.serve(
        a6920af8_2f39_417b_b112_ced60f6d4ba7.route(),
        req,
        context,
        Nil,
      )
    routes.Uuid -> route.serve(uuid.route(), req, context, Nil)
    routes.UuidSource -> route.serve(uuid_source.route(), req, context, Nil)
    routes.UuidTxt | routes.WellKnownUuid ->
      route.serve(well_known_uuid.route(), req, context, Nil)
    routes.Yarn -> route.serve(yarn.route(), req, context, Nil)
    routes.RobotsTxt -> route.serve(robots_txt.route(), req, context, Nil)
    routes.SitemapXml -> route.serve(sitemap_xml.route(), req, context, Nil)
  }
}
