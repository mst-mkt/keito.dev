import client
import dev/story/viewer_client

pub fn main() -> Nil {
  client.main()
  viewer_client.enhance()
}
