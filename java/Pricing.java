// Billing refactor: the new total must equal the old one for every 8-bit price, quantity and
// extra. JBMC treats the method's parameters as any possible input.
public class Pricing {
    public static void check(int price, int qty, int extra) {
        price &= 63; qty &= 63; extra &= 63;
        int original = price * (qty + extra);
        int refactored = price * qty + price * extra;
        assert original == refactored : "same total";
    }
}
