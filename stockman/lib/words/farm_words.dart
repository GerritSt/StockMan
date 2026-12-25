/// The words that farmers use, in one place. Change one on the right, and it changes on every page, in every
/// button and in every file.
///
/// - On the left stands what it is called in the code. Leave that as it is.
/// - Write the word as it stands inside a sentence, without a capital. The app makes the capital itself.
/// - Words that belong together, such as ent, geënt and entstof, stand together. Change them together.
///
/// The Afrikaans sentences are in the folder `afrikaans/`. They use these words between [ and ], such as
/// "Nuwe [group]".
const farmWords = {
  // The cattle.
  'herd': 'trop', // Gerrit's choice, 25 December 2026. Or: kudde, beeste.
  'group': 'groep', // Gerrit's choice. A few cattle that walk together and move to a camp together.
  'groups': 'groepe',
  'steer': 'os', // Or: tollie.
  'steers': 'osse',
  'heiferCalf': 'verskalf',
  'bullCalf': 'bulkalf',
  'mother': 'ma', // Or: moer.
  'father': 'vaar', // Or: pa, bul.
  // Tags and marks.
  'tag': 'plaatjie', // Or: oorplaatjie, oormerk. Most farmers call a cut in the ear an oormerk.
  'tags': 'plaatjies',
  'mark': 'brandmerk', // The mark of the farm, such as KB3.
  'brand': 'brand',
  'branded': 'gebrand',
  'tattoo': 'tatoe',
  'tattooed': 'getatoeëer',

  // At the crush.
  'session': 'sessie', // Or: ronde, werksdag. The work of one time at the crush.
  'sessions': 'sessies',
  'vaccinate': 'ent',
  'vaccinated': 'geënt',
  'vaccine': 'entstof',
  'deworm': 'doseer', // Or: ontwurm.
  'dewormed': 'gedoseer',
  'dewormer': 'doseermiddel',
  'dip': 'dip',
  'dipped': 'gedip',
  'castrate': 'kastreer', // Or: sny.
  'castrated': 'gekastreer',
  'dehorn': 'onthoring',
  'dehorned': 'onthoring',
  'condition': 'kondisie',
  'pregnancy': 'dragtigheid',
  'pregnancyCheck': 'dragtigheidstoets',
  'notPregnant': 'nie dragtig nie', // Or: leeg, oop.
  'inspect': 'kyk deur',
  'inspection': 'ondersoek',

  // Coming and going.
  'birth': 'kalwing',
  'death': 'vrek',
  'died': 'gevrek',
  'missing': 'weg', // Or: vermis.
  'abattoir': 'slagpale',

  // Sick cattle and medicine.
  'treat': 'dokter', // Or: behandel.
  'treated': 'gedokter',
  'lame': 'kreupel', // Or: mank.
  'medicine': 'medisyne',
  'batch': 'lotnommer', // Or: batch. As it stands on the bottle.
  'noSlaughter': 'onttrekkingsperiode',

  // How the app talks.
  'save': 'stoor', // Or: bêre.
  'saved': 'gestoor',
  'undo': 'vat terug',
  'attention': 'kyk hierna',
};
