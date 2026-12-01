import { Result$Error, Result$Ok } from "gleam:prelude";

export const open = (name: string) => {
  return caches.open(name);
};

export const match = async (cache: Cache, key: string) => {
  const found = await cache.match(key);
  return found === undefined ? Result$Error(undefined) : Result$Ok(found);
};

export const put = (cache: Cache, key: string, response: Response) => {
  return cache.put(key, response);
};

export const bytes = async (response: Response) => {
  return new Uint8Array(await response.arrayBuffer());
};
