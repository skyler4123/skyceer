// System identity — BE↔FE MIRROR (see docs/CONSTANTS.md "System name").
//
// SYSTEM_NAME is the single FE home of the product name. It mirrors
// SYSTEM_NAME in config/initializers/constants.rb (BE) 1:1. The two MUST
// stay in sync: change both in the same commit, or the UI and the server
// will disagree on the product name. Casings are DERIVED from this one
// value — never store a second literal, and never write the brand as a
// new literal in app code: use SYSTEM_NAME where the name itself is the
// content (wordmarks, titles), or drop the word from sentences entirely.
export const SYSTEM_NAME = "Skyceer";
export const SYSTEM_NAME_UPCASE = SYSTEM_NAME.toUpperCase();
