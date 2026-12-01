export const isSupported = () => "NDEFReader" in globalThis;

export const newReader = () => new NDEFReader();

export const write = (reader: NDEFReader, recordType: string, data: string) => {
  return reader.write({ records: [{ recordType, data }] });
};
