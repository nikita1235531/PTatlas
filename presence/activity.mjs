export function activity(data, now = Date.now() / 1000) {
  if (data?.enabled !== true || !Number.isFinite(data.time) || Math.abs(now - data.time) > 40) return null;
  if (!Number.isInteger(data.bag) || data.bag < 0 || data.bag > 100) return null;
  if (typeof data.rate !== "string" || !/^[0-9.,]+[a-zA-Z]*$/.test(data.rate) || data.rate.length > 32) return null;
  return { details: data.rate + " honey / h", state: "Backpack " + data.bag + "%", instance: false };
}
