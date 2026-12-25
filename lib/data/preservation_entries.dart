import '../models/preservation_entry.dart';

const List<PreservationEntry> preservationEntries = <PreservationEntry>[
  PreservationEntry(
    id: 'lacto-fermentation',
    title: 'Lacto-Fermentation',
    method: 'Fermenting',
    region: 'Northern and Eastern Europe',
    era: 'Neolithic period to present',
    summary:
        'Salt-brined vegetables ferment through lactic acid bacteria, creating a sour, stable food with a long tradition in European households.',
    ingredients: <String>[
      'Fresh cabbage or seasonal vegetables',
      'Non-iodized salt',
      'Filtered water',
      'Optional caraway, dill, or garlic',
    ],
    steps: <String>[
      'Wash and shred or slice the vegetables.',
      'Mix with salt and pack tightly into a clean crock, leaving headspace.',
      'Submerge under brine and weigh down with a clean follower or jar.',
      'Ferment at cool room temperature, tasting daily until pleasantly sour.',
      'Transfer to the refrigerator when the desired acidity is reached.',
    ],
    storageLife: 'Several months refrigerated when kept under brine.',
    safetyNotes:
        'Use a tested salt ratio, keep vegetables submerged, and discard ferments with mold, putrid odor, or slimy texture.',
    sourceNote:
        'Montgomery, "Food Fermentation" in Preservation of Food by Fermentation (2013); traditional European sauerkraut practice.',
  ),
  PreservationEntry(
    id: 'sun-drying',
    title: 'Sun Drying',
    method: 'Drying',
    region: 'Mediterranean, Middle East, and arid regions',
    era: 'Prehistoric to present',
    summary:
        'Thin slices of fruit, herbs, and vegetables dry in sun and moving air, concentrating flavor while reducing the water needed for spoilage.',
    ingredients: <String>[
      'Ripe fruits, herbs, or vegetables',
      'Clean water for washing',
      'Muslin or fine drying screens',
      'Optional approved sulfiting agent for fruits',
    ],
    steps: <String>[
      'Wash produce thoroughly and remove damaged portions.',
      'Slice thinly so pieces dry evenly and quickly.',
      'Spread in a single layer on screens with free airflow.',
      'Dry in sunlight, turning regularly until pieces are leathery or brittle.',
      'Condition in a jar for several days, shaking daily before storage.',
    ],
    storageLife: 'Six to twelve months in airtight, dark storage when fully dried.',
    safetyNotes:
        'Finish in a dehydrator or oven in humid climates, and discard dried food showing moisture, mold, or insect damage.',
    sourceNote:
        'FAO guidance on solar drying; USDA National Center for Home Food Preservation drying recommendations.',
  ),
  PreservationEntry(
    id: 'salt-curing',
    title: 'Salt Curing',
    method: 'Curing',
    region: 'Mediterranean and Northern Europe',
    era: 'Ancient world to nineteenth century',
    summary:
        'Salt draws moisture from fish and meat while inhibiting spoilage organisms, a backbone of preservation before refrigeration.',
    ingredients: <String>[
      'Fresh fish, pork, or beef',
      'Coarse curing salt',
      'Clean crock or curing box',
      'Optional sugar and spices',
    ],
    steps: <String>[
      'Trim the meat or fish and remove excess surface moisture.',
      'Rub thoroughly with salt and place on a rack to drain.',
      'Reapply salt at regular intervals according to a tested recipe.',
      'Keep the cure cool, covered, and protected from insects.',
      'Rinse, dry, and store or cook according to the tested method.',
    ],
    storageLife: 'Weeks to months depending on salt strength, temperature, and humidity.',
    safetyNotes:
        'Curing alone does not make meat shelf-stable; use tested recipes and controlled temperatures, including nitrite where required.',
    sourceNote:
        'FAO manuals on salt curing of fish; USDA FSIS guidance on cured meats.',
  ),
  PreservationEntry(
    id: 'smoking',
    title: 'Smoking',
    method: 'Smoking',
    region: 'Northern Europe and North America',
    era: 'Prehistoric to present',
    summary:
        'Food exposed to smoke from smoldering hardwood gains flavor, surface drying, and some antimicrobial compounds from the smoke.',
    ingredients: <String>[
      'Cured fish or meat',
      'Hardwood such as oak, hickory, or beech',
      'Smokehouse racks or hooks',
      'Clean wrapping paper',
    ],
    steps: <String>[
      'Cure the food first using a tested recipe.',
      'Dry the surface until it feels tacky before smoking.',
      'Maintain a thin, steady smoke in a vented smoker.',
      'Smoke at the temperature and duration specified for the food.',
      'Cool promptly and wrap or refrigerate as the method requires.',
    ],
    storageLife:
        'Days for cold-smoked foods; longer for fully cooked products under refrigeration.',
    safetyNotes:
        'Cold smoking is not a preservation step by itself; use cured products and control temperature to prevent botulism and spoilage.',
    sourceNote:
        'USDA FSIS meat smoking guidance; historic smokehouse manuals from Northern Europe and North America.',
  ),
  PreservationEntry(
    id: 'root-cellaring',
    title: 'Root Cellaring',
    method: 'Cold Storage',
    region: 'Northern Europe and North America',
    era: 'Eighteenth to mid-twentieth century',
    summary:
        'Cool, humid, dark storage slows respiration and decay in roots, tubers, and winter vegetables without canning or drying.',
    ingredients: <String>[
      'Unbruised roots and tubers',
      'Clean sand, sawdust, or straw',
      'Ventilated crates or bins',
      'Water for humidity management',
    ],
    steps: <String>[
      'Harvest crops before frost and avoid bruising or cutting roots.',
      'Cure potatoes and onions briefly in a warm, dry place.',
      'Layer produce in bins with clean sand, sawdust, or straw.',
      'Keep the cellar dark, vented, and near freezing without freezing the crop.',
      'Inspect regularly and remove any spoiled items immediately.',
    ],
    storageLife: 'Through winter for suitable crops when conditions remain cold and humid.',
    safetyNotes:
        'Discard spoiled or sprouted produce, keep potatoes away from light, and never store damaged roots with sound ones.',
    sourceNote:
        'USDA and university extension root-cellaring bulletins; nineteenth-century household storage manuals.',
  ),
  PreservationEntry(
    id: 'oil-confit',
    title: 'Oil Confit',
    method: 'Curing',
    region: 'Gascony, Southern France',
    era: 'Medieval to modern period',
    summary:
        'Salt-cured duck or goose is cooked slowly in its own rendered fat, then sealed under fat in a traditional preservation method.',
    ingredients: <String>[
      'Duck or goose pieces',
      'Coarse salt',
      'Garlic and thyme',
      'Rendered duck or goose fat',
    ],
    steps: <String>[
      'Rub meat with salt and aromatics and cure under refrigeration.',
      'Rinse and dry the pieces before cooking.',
      'Cook gently in rendered fat until the meat is tender.',
      'Pack hot into sterile containers and cover completely with fat.',
      'Store in a cool dark place or refrigerate according to the tested recipe.',
    ],
    storageLife: 'Several weeks in a cool cellar; longer under refrigeration.',
    safetyNotes:
        'Fat-sealed low-acid foods can support botulism; use tested recipes, chill promptly, and refrigerate unless a validated shelf-stable process is used.',
    sourceNote:
        'Larousse Gastronomique; traditional Gascon confit de canard methods.',
  ),
  PreservationEntry(
    id: 'pickling-in-vinegar',
    title: 'Pickling in Vinegar',
    method: 'Pickling',
    region: 'Mediterranean and Northern Europe',
    era: 'Ancient world to present',
    summary:
        'Vegetables packed in vinegar brine acquire a sharp acidity that slows spoilage and gives preserved produce its characteristic tang.',
    ingredients: <String>[
      'Firm vegetables such as cucumbers or onions',
      'Vinegar with known acidity',
      'Clean water',
      'Pickling salt and spices',
    ],
    steps: <String>[
      'Wash and cut vegetables to an even size.',
      'Prepare a vinegar brine from a tested recipe.',
      'Pack vegetables tightly into clean jars with spices.',
      'Pour hot brine over the vegetables, leaving proper headspace.',
      'Seal and process or refrigerate according to the tested method.',
    ],
    storageLife: 'Up to a year unopened with tested recipes; refrigerate after opening.',
    safetyNotes:
        'Use vinegar of known five percent acidity and tested ratios; low-acid vinegar pickles require refrigeration or processing.',
    sourceNote:
        'Apicius, De re coquinaria; USDA National Center for Home Food Preservation pickling guidance.',
  ),
  PreservationEntry(
    id: 'sugar-preserving',
    title: 'Sugar Preserving',
    method: 'Curing',
    region: 'Middle East and Europe',
    era: 'Medieval to nineteenth century',
    summary:
        'Fruit cooked with sugar binds water and creates a dense preserve that captures summer flavor for winter tables.',
    ingredients: <String>[
      'Fresh fruit',
      'Granulated sugar',
      'Lemon juice or another acid',
      'Sterilized preserving jars',
    ],
    steps: <String>[
      'Wash, peel, and cut fruit into uniform pieces.',
      'Combine with sugar and acid in a heavy pot.',
      'Cook slowly until the fruit reaches the tested gel or preserve stage.',
      'Ladle hot into sterile jars and wipe the rims.',
      'Seal and process according to the tested recipe.',
    ],
    storageLife: 'Up to a year unopened when properly sealed.',
    safetyNotes:
        'Use tested acid, sugar, and pectin ratios; inadequate acid or a failed seal can allow mold and spoilage.',
    sourceNote:
        'USDA National Center for Home Food Preservation jams and fruit preserves; medieval and early modern European preserve recipes.',
  ),
];
