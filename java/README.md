# A slow Java check, answered by Levin

`Pricing.java` checks a billing refactor: the new total must equal the old one for every
6-bit price, quantity and extra. JBMC proves it for all of them.

You need **JBMC** (part of the official CBMC release packages:
https://github.com/diffblue/cbmc/releases) and a JDK. From this folder, with the repo's
`levin-sat` script copied here:

```sh
javac -g --release 8 Pricing.java
jbmc Pricing --function Pricing.check --external-sat-solver ./levin-sat
```

JBMC prints its own `VERIFICATION SUCCESSFUL`. Measured on our machine (JBMC 5.95.1):

| | time |
|---|---|
| JBMC alone | 74 s |
| JBMC with Levin | 11 s, every piece's proof checked |

For a harder one, change `63` to `127` (7-bit): JBMC alone did not finish in 5 minutes, and
Levin answered in 64-104 s. Only the numbered formula is sent: no class names or code.
