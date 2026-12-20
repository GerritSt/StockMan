# StockMan vocabulary and rules

| Term | Meaning |
| --- | --- |
| Account | One farming business operates one or more farms. See [decision 0002](docs/adr/0002-business-account.md). |
| Cattle owner | The person or business that owns an animal. They may have no login. See [decision 0003](docs/adr/0003-managed-cattle.md). |
| Manager | A person appointed to manage work on specific farms. The original recorder stays identified after staff changes. |
| User | One person's authenticated identity. A membership links the person to the business. The farms they can use depend on access grants. |
| Farmer | Initially a commercial beef farmer. The operator recording a job and the buyer may be different people. |
| Farm / camp | A farm contains camps. A camp is a location within one farm. The app opens the only available location or asks the operator to choose. |
| Animal / cattle | One animal is a row in `cattle`. Use the stable ID for references. Keep the ear tag as text including leading zeros. A tag is a lookup value. |
| Group | Cattle move between groups. Groups move between camps on a farm. The current client has only a label. See [0004](docs/adr/0004-group-movements.md). |
| Family tree | Relationships between cattle independent of location and owner. Proposed direct links are dam and sire where known. See [0005](docs/adr/0005-cattle-parentage.md). |
| Observation | One actual measurement or action. Two identical readings can be genuine. A retry of one observation must never create another. |
| Activity type | Record or operation with defined meaning and permissions. |
| Template | A named, editable setup for one activity. A job keeps the revision it started with. |
| Job | One run of an activity with its own list, shared details, results and progress. |
| Field session | One pass with one or more jobs. Identify the animal once. Confirm results separately. See [Activities](docs/features/activities.md). |
| Local save / acknowledgement | The Activities MVP saves on one device. An acknowledgement from the server is separate and still proposed. |

The current app queries a person's farms directly. A location is scoped by user, farm and camp. Server-side grants in the [design lab](design-lab/README.md) have yet to replace the legacy link. Same-named camps can occur on different farms. Use IDs for every operation.

The source of truth for implemented behaviour is [the client](stockman/lib/src). [Pilot stories](docs/product/prd.md) specify desired behaviour. [Decisions](docs/adr/README.md) separate proposals from commitments. If they disagree, document the gap before coding.
