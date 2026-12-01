export const isSupported = () => typeof navigator.share === "function";

export const share = (title: string, url: string) => {
  return navigator.share({ title, url });
};
