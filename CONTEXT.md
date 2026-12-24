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
| Group | Use a number such as Group 1 for now. Cattle move between groups. Groups move between camps on a farm. The current client has only a label. See [0004](docs/adr/0004-group-movements.md). |
| Family tree | Relationships between cattle independent of location and owner. Proposed direct links are dam and sire where known. See [0005](docs/adr/0005-cattle-parentage.md). |
| Observation | One actual measurement or action. Two identical readings can be genuine. A retry of one observation must never create another. |
| Activity type | What the result means and which checks, permissions and effects it requires. |
| Input format | How someone answers. Start with a tick list, measurement with unit, choice or short text. Several activities can share the same format. |
| Template | A named, editable setup for one activity. A job keeps the revision it started with. |
| Job | One run of an activity with its own list, shared details, results and progress. |
| Activity session (field session) | One pass with one or more independent jobs. [One person at a time](docs/adr/0008-single-recorder.md) records across all its jobs. |
| Recorder | The authorised person entering results for the session. Viewing results does not grant recording access. |
| Local save / acknowledgement | The Activities MVP saves on one device. An acknowledgement from the server is separate and still proposed. |

The current app queries a person's farms directly. A location is scoped by user, farm and camp. Server-side grants in the [design lab](design-lab/README.md) have yet to replace the legacy link. Same-named camps can occur on different farms. Use IDs for every operation.

The source of truth for implemented behaviour is [the client](https://github.com/GerritSt/StockMan/tree/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src). [Pilot stories](docs/product/prd.md) specify desired behaviour. [Decisions](docs/adr/README.md) separate proposals from commitments. If they disagree, document the gap before coding.
