import "server-only";
import { api } from "./api";

/**
 * Whether buying and renewing is open (the admin flag «پرداخت آنلاین و خرید اشتراک», `purchasable` of GET /v1/plans).
 * While it is off, nothing on the site may offer a renewal or a purchase: no renewal banner, no price to pay.
 * Unknown (the API didn't answer) counts as closed.
 */
export async function paymentsOpen(): Promise<boolean> {
  const res = await api.GET("/v1/plans", { params: { header: { "Accept-Language": "fa" } }, next: { revalidate: 60 } }).catch(() => null);
  return res?.data?.purchasable === true;
}
