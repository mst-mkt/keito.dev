import features/blog/embed.{
  Docswell, GitHubPermalink, GitHubRepository, HexPackage, Iframe, LinkCard,
  NpmPackage, Slidev, SpeakerDeck, Tweet, YouTube,
}
import features/blog/embed/components/github_permalink.{Range, WholeFile}
import gleam/list

pub fn link_card_accepts_any_http_url_test() {
  let url = "https://nuten.keito.dev/"

  let result = embed.from_tag("LinkCard", [#("url", url)])

  assert result == Ok(LinkCard(url))
}

pub fn non_http_url_is_rejected_test() {
  let url = "ftp://keito.dev/"

  let result = embed.from_tag("LinkCard", [#("url", url)])

  assert result == Error("<LinkCard> does not support ftp://keito.dev/.")
}

pub fn github_repository_reads_owner_and_repo_test() {
  let url = "https://github.com/mst-mkt/nuten"

  let result = embed.from_tag("GitHubRepository", [#("url", url)])

  assert result == Ok(GitHubRepository(url:, owner: "mst-mkt", repo: "nuten"))
}

pub fn github_repository_requires_repo_path_test() {
  let url = "https://github.com/mst-mkt"

  let result = embed.from_tag("GitHubRepository", [#("url", url)])

  assert result
    == Error("<GitHubRepository> does not support https://github.com/mst-mkt.")
}

pub fn tweet_reads_status_id_test() {
  let url = "https://x.com/mst_mkt_/status/1"

  let result = embed.from_tag("Tweet", [#("url", url)])

  assert result == Ok(Tweet(url:, id: "1"))
}

pub fn tweet_accepts_twitter_domain_test() {
  let url = "https://twitter.com/mst_mkt_/status/1"

  let result = embed.from_tag("Tweet", [#("url", url)])

  assert result == Ok(Tweet(url:, id: "1"))
}

pub fn speaker_deck_accepts_deck_url_test() {
  let url = "https://speakerdeck.com/speakerdeck/introduction-to-speakerdeck"

  let result = embed.from_tag("SpeakerDeck", [#("url", url)])

  assert result == Ok(SpeakerDeck(url))
}

pub fn docswell_accepts_slide_url_test() {
  let url = "https://www.docswell.com/s/gaspanik/5VJNN3-2026-10-21-154052"

  let result = embed.from_tag("Docswell", [#("url", url)])

  assert result == Ok(Docswell(url))
}

pub fn slidev_accepts_any_host_test() {
  let url = "https://talks.mk.gg/2026/vuefes-japan/1"

  let result = embed.from_tag("Slidev", [#("url", url)])

  assert result == Ok(Slidev(url:, host: "talks.mk.gg"))
}

pub fn youtube_accepts_video_urls_test() {
  let urls = [
    "https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=30",
    "https://youtube.com/watch?v=dQw4w9WgXcQ",
    "https://www.youtube.com/shorts/tPEE9ZwTmy0",
    "https://youtu.be/dQw4w9WgXcQ",
  ]

  let results =
    list.map(urls, fn(url) { embed.from_tag("YouTube", [#("url", url)]) })

  assert results == list.map(urls, fn(url) { Ok(YouTube(url)) })
}

pub fn youtube_channel_is_rejected_test() {
  let url = "https://www.youtube.com/@RickAstleyYT"

  let result = embed.from_tag("YouTube", [#("url", url)])

  assert result
    == Error(
      "<YouTube> does not support https://www.youtube.com/@RickAstleyYT.",
    )
}

pub fn npm_package_reads_name_test() {
  let url = "https://www.npmjs.com/package/vite"

  let result = embed.from_tag("NpmPackage", [#("url", url)])

  assert result == Ok(NpmPackage(url:, name: "vite"))
}

pub fn npm_package_reads_scoped_name_test() {
  let url = "https://www.npmjs.com/package/@mst-mkt/mixi2-application-sdk-ts"

  let result = embed.from_tag("NpmPackage", [#("url", url)])

  assert result
    == Ok(NpmPackage(url:, name: "@mst-mkt/mixi2-application-sdk-ts"))
}

pub fn hex_package_reads_name_test() {
  let url = "https://hex.pm/packages/budoux"

  let result = embed.from_tag("HexPackage", [#("url", url)])

  assert result == Ok(HexPackage(url:, name: "budoux"))
}

pub fn iframe_defaults_to_16_by_9_test() {
  let url = "https://the-vue-toolchain-reimagined.void.app/"

  let result = embed.from_tag("Iframe", [#("url", url)])

  assert result == Ok(Iframe(url:, aspect_ratio: "16 / 9"))
}

pub fn iframe_reads_aspect_ratio_test() {
  let url = "https://the-vue-toolchain-reimagined.void.app/"

  let result = embed.from_tag("Iframe", [#("url", url), #("aspect", "4/3")])

  assert result == Ok(Iframe(url:, aspect_ratio: "4/3"))
}

pub fn hex_package_version_url_is_rejected_test() {
  let url = "https://hex.pm/packages/budoux/1.0.0"

  let result = embed.from_tag("HexPackage", [#("url", url)])

  assert result
    == Error(
      "<HexPackage> does not support https://hex.pm/packages/budoux/1.0.0.",
    )
}

pub fn embed_requires_url_attribute_test() {
  let result = embed.from_tag("Tweet", [])

  assert result == Error("<Tweet> requires a url attribute.")
}

pub fn unknown_tag_is_not_embed_test() {
  let result = embed.from_tag("Rabbit", [#("url", "https://example.com")])

  assert result == Error("<Rabbit> is not an embed.")
}

pub fn host_is_case_insensitive_test() {
  let url = "https://GitHub.com/mst-mkt/nuten"

  let result = embed.from_tag("GitHubRepository", [#("url", url)])

  assert result == Ok(GitHubRepository(url:, owner: "mst-mkt", repo: "nuten"))
}

pub fn github_permalink_reads_line_range_test() {
  let url =
    "https://github.com/mst-mkt/keito.dev/blob/1a8a2db/src/server/router.gleam#L10-L20"

  let result = embed.from_tag("GitHubPermalink", [#("url", url)])

  assert result
    == Ok(GitHubPermalink(
      url:,
      owner: "mst-mkt",
      repo: "keito.dev",
      ref: "1a8a2db",
      path: "src/server/router.gleam",
      lines: Range(10, 20),
    ))
}

pub fn single_line_permalink_is_one_line_range_test() {
  let url = "https://github.com/mst-mkt/keito.dev/blob/1a8a2db/gleam.toml#L5"

  let assert Ok(GitHubPermalink(lines:, ..)) =
    embed.from_tag("GitHubPermalink", [#("url", url)])

  assert lines == Range(5, 5)
}

pub fn permalink_without_lines_embeds_whole_file_test() {
  let url = "https://github.com/mst-mkt/keito.dev/blob/1a8a2db/gleam.toml"

  let assert Ok(GitHubPermalink(lines:, ..)) =
    embed.from_tag("GitHubPermalink", [#("url", url)])

  assert lines == WholeFile
}

pub fn reversed_line_range_is_rejected_test() {
  let url =
    "https://github.com/mst-mkt/keito.dev/blob/1a8a2db/gleam.toml#L20-L10"

  let result = embed.from_tag("GitHubPermalink", [#("url", url)])

  assert result
    == Error(
      "<GitHubPermalink> does not support https://github.com/mst-mkt/keito.dev/blob/1a8a2db/gleam.toml#L20-L10.",
    )
}
