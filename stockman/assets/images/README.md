# Pictures in the app

| File | Where it shows | From |
| --- | --- | --- |
| `sample_farm.jpg` | On top of the farm page of the sample farm | [U.S. Department of Agriculture](https://www.flickr.com/photos/usdagov/8433750688), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| `google_g.png` | On the button Continue with Google | The sign of Google, in the colours and on the white that [its rules](https://developers.google.com/identity/branding-guidelines) ask |

The licence of the photo asks for this credit, so keep its row as long as the picture is used. Add only pictures that may be published, each with a row here.

## The app's icon

The icon stands in [`assets/icon`](../icon) and isn't loaded by the app itself.

| File | What it is | From |
| --- | --- | --- |
| `stockman_logo_test_1.png` | The logo as Gerrit drew it. It was never saved here before 26 December 2026. | Gerrit Stemmet |
| `stockman.svg` | The same bull for small sizes: both halves are the mean of the two drawn ones, it stands in the middle, it is bigger, and the line between horns and head is a bit wider | Drawn over the logo |

Android draws it from `bull.xml` in `android/app/src/main/res/values`, with the same two paths as the `.svg`. Change them together. A test says so when they differ.
