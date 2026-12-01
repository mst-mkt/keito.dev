import features/blog/embed/api/cache
import features/blog/embed/api/remote.{Failed, Found, Gone}
import gleam/dynamic.{type Dynamic}

fn metadata(fetched_at: String) -> Dynamic {
  dynamic.properties([
    #(dynamic.string("fetched_at"), dynamic.string(fetched_at)),
  ])
}

pub fn cache_fetched_within_a_day_is_fresh_test() {
  let metadata = metadata("1000")

  let result = cache.is_stale(metadata, at: 1000 + 24 * 60 * 60)

  assert result == False
}

pub fn cache_older_than_a_day_is_stale_test() {
  let metadata = metadata("1000")

  let result = cache.is_stale(metadata, at: 1000 + 24 * 60 * 60 + 1)

  assert result == True
}

pub fn cache_without_fetch_time_is_stale_test() {
  let metadata = dynamic.nil()

  let result = cache.is_stale(metadata, at: 1000)

  assert result == True
}

pub fn found_response_is_cached_for_30_days_test() {
  let result = cache.entry(Found("{}"), cached: True)

  assert result == Ok(#("{}", 30 * 24 * 60 * 60))
}

pub fn gone_resource_is_remembered_for_30_days_test() {
  let result = cache.entry(Gone, cached: True)

  assert result == Ok(#("", 30 * 24 * 60 * 60))
}

pub fn failure_without_cache_is_retried_after_an_hour_test() {
  let result = cache.entry(Failed, cached: False)

  assert result == Ok(#("", 60 * 60))
}

pub fn failure_keeps_existing_cache_test() {
  let result = cache.entry(Failed, cached: True)

  assert result == Error(Nil)
}
