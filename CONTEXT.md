# StockMan vocabulary and rules

| Term | Meaning |
| --- | --- |
| Account | One farming business owns one or more farms. See [decision 0002](docs/adr/0002-business-account.md). |
| User | One person's authenticated identity. A membership links the person to the business. The farms they can use depend on access grants. |
| Farmer | Initially a commercial beef farmer. The operator recording a job and the buyer may be different people. |
| Farm / camp | A farm contains camps. A camp is a location within one farm. The current home screen loads the first of each. |
| Animal / cattle | One animal is a row in `cattle`. Use the stable ID for references. Keep the ear tag as text including leading zeros. A tag is a lookup value. |
| Group | A label in today's client. A managed group is still proposed. |
| Observation | One actual measurement or action. Two identical readings can be genuine. A retry of one observation must never create another. |
| Session | In field discussions, a series of jobs on animals. Distinguish this from an authenticated login session. |
| Local save / acknowledgement | A durable save on the phone versus a server receipt. This distinction belongs to the proposed sync design. |

The source of truth for implemented behaviour is [the client](stockman/lib/src). [Pilot stories](docs/product/prd.md) specify desired behaviour. [Decisions](docs/adr/README.md) separate proposals from commitments. If they disagree, document the gap before coding.
