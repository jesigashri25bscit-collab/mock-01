class HeritageStory {
  const HeritageStory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.region,
    required this.era,
    required this.readTime,
    required this.methodTag,
    required this.imageAsset,
    required this.openingQuote,
    required this.history,
    required this.culturalSignificance,
    required this.traditionalPractices,
  });

  final String id;
  final String title;
  final String subtitle;
  final String region;
  final String era;
  final String readTime;
  final String methodTag;
  final String imageAsset;
  final String openingQuote;
  final String history;
  final String culturalSignificance;
  final List<String> traditionalPractices;
}

const List<HeritageStory> kHeritageStories = <HeritageStory>[
  HeritageStory(
    id: 'salt-roads-winter-crocks',
    title: 'The Winter Crock Tradition',
    subtitle: 'How salt and wild fermentation carried Europe through frost',
    region: 'Northern & Eastern Europe',
    era: 'Neolithic to present',
    readTime: '3 min read',
    methodTag: 'Fermenting',
    imageAsset: 'assets/images/featured_fermentation.jpg',
    openingQuote:
        '“A cellar lined with full stoneware crocks was once a household’s quiet promise that winter would be met with warmth and nourishment.”',
    history:
        'Across Poland, Alsace, Germany, and the Baltic coast, lacto-fermentation emerged thousands of years before mechanical refrigeration. Communities learned that shredded cabbage, beets, and turnips packed tightly with coarse salt would draw out their own juice and invite lactic acid bacteria to protect the harvest from spoilage.',
    culturalSignificance:
        'Autumn cabbage-shredding days brought neighbors, grandparents, and children together around long wooden tables. Family stoneware crocks were treasured heirlooms passed between generations, and the tangy sourness of krauts and brined roots became an unmistakable signature of winter hospitality.',
    traditionalPractices: <String>[
      'Hand-packing salted vegetables tightly in heavy glazed earthenware crocks.',
      'Weighing down lids with clean river stones to keep every leaf beneath the brine.',
      'Aging batches in cool, dark root cellars where slow fermentation deepens flavor.',
      'Sharing starter brine and wooden tampers between neighboring kitchens each harvest.',
    ],
  ),
  HeritageStory(
    id: 'rooftops-of-the-sun',
    title: 'Rooftops of the Sun',
    subtitle: 'Turning coastal light and desert winds into winter sweetness',
    region: 'Mediterranean & Middle East',
    era: 'Prehistoric to present',
    readTime: '3 min read',
    methodTag: 'Drying',
    imageAsset: 'assets/images/method_drying.jpg',
    openingQuote:
        '“To dry a fig in late August is to fold a week of sunlight neatly away for January.”',
    history:
        'Along the sun-drenched terraces of Greece, southern Italy, Anatolia, and the Levant, solar dehydration is among the oldest recorded food sciences. Farmers discovered that thinly sliced tomatoes, figs, apricots, and mountain herbs arranged in warm, moving air would shed moisture rapidly and resist decay.',
    culturalSignificance:
        'Woven reed trays resting on whitewashed roofs and courtyard stone walls marked the changing seasons. Drying fruit and herbs was deeply communal—often accompanied by songs, storytelling, and sharing sweet sun-cured treats with travelers along Silk Road trade routes.',
    traditionalPractices: <String>[
      'Harvesting fruit and tomatoes at peak ripeness on dry, breezy mornings.',
      'Spreading produce in single layers on woven reed or fine muslin screens.',
      'Turning each piece by hand at midday and covering trays before evening dew.',
      'Conditioning fully dried harvests in airtight clay jars or linen sacks.',
    ],
  ),
  HeritageStory(
    id: 'vinegar-and-spice-jars',
    title: 'Jars of Acid & Spice',
    subtitle: 'From ancient Roman banquets to everyday pantry shelves',
    region: 'Mediterranean & South Asia',
    era: 'Ancient world to present',
    readTime: '3 min read',
    methodTag: 'Pickling',
    imageAsset: 'assets/images/method_pickling.jpg',
    openingQuote:
        '“A well-kept pickle captures not only a vegetable, but the spices, climate, and hand of the cook who sealed it.”',
    history:
        'Archaeological records trace vinegar and acid preservation back to ancient Mesopotamia, while Roman texts like Apicius recorded aromatic brines of mustard seed, coriander, and herbs. As vinegar, oil, and spice preservation spread across trade empires, each region forged its own distinct balance of sourness, salt, and heat.',
    culturalSignificance:
        'In households across Europe, the Middle East, and South Asia, rows of glistening jars are symbols of preparedness and generosity. A small dish of pickles served beside bread, rice, or roasted meats transforms even the simplest meal into an invitation to linger at the table.',
    traditionalPractices: <String>[
      'Infusing vinegar or oil brines with whole peppercorns, mustard seeds, and garlic.',
      'Selecting firm, unblemished garden produce for lasting crunch.',
      'Scalding glass jars cleanly before packing hot brine to the proper headspace.',
      'Allowing jars to rest in a cool cupboard so spices mellow and harmonize.',
    ],
  ),
  HeritageStory(
    id: 'hearth-and-hardwood-smoke',
    title: 'Smoke from the Forest Hearth',
    subtitle: 'How native woods shaped regional flavor and keeping craft',
    region: 'Northern Europe & North America',
    era: 'Prehistoric to present',
    readTime: '2 min read',
    methodTag: 'Smoking',
    imageAsset: 'assets/images/method_smoking.jpg',
    openingQuote:
        '“Every smokehouse speaks in the dialect of its surrounding forest—oak, beech, alder, or hickory.”',
    history:
        'Early cooks noticed that fish, cheeses, and meats hung near the rafters above a smoldering hardwood hearth kept longer and resisted insects. Paired with salt curing, controlled smoke gently dried surfaces while infusing foods with complex, protective aromas.',
    culturalSignificance:
        'Smokehouses once stood beside coastal fishing wharves and farmsteads as gathering landmarks. Traditional techniques remain celebrated in Nordic alder-smoked fish, Alpine smoked cheeses, and Appalachian hickory-cured provisions.',
    traditionalPractices: <String>[
      'Curing food in salt first so moisture drops before entering the smoke.',
      'Using seasoned native hardwoods rather than resinous softwoods.',
      'Maintaining thin, steady wisps of aromatic smoke with calm airflow.',
      'Cooling smoked goods promptly and wrapping in breathable butcher paper.',
    ],
  ),
  HeritageStory(
    id: 'snacks-of-the-spice-trail',
    title: 'Provisions of the Long Road',
    subtitle: 'Pocketable heritage snacks built to travel across seasons',
    region: 'Middle East, Central Asia & Europe',
    era: 'Medieval to modern period',
    readTime: '2 min read',
    methodTag: 'Curing',
    imageAsset: 'assets/images/cat_traditional_snacks.jpg',
    openingQuote:
        '“Before modern packaging, shepherds and traders relied on fruit leather, spiced nuts, and crisp hearth bread for the road.”',
    history:
        'Nomadic herders, pilgrims, and caravans required nourishing foods that stayed light and intact over weeks of travel. Combining orchard fruit purees dried into pliable sheets with salt-roasted seeds, nuts, and dense crackers solved one of history’s earliest logistics challenges.',
    culturalSignificance:
        'What began as essential journey rations evolved into beloved festive sweets and afternoon tea companions. Passing down a recipe for rolled apricot leather or toasted spiced seeds keeps agrarian craft alive in modern kitchens.',
    traditionalPractices: <String>[
      'Spreading cooked fruit puree thinly over oiled cloth or parchment to dry evenly.',
      'Toasting nuts and pumpkin seeds gently with coarse salt and warming spices.',
      'Storing crisp heritage crackers inside dry tins lined with clean paper.',
      'Rolling dried fruit sheets tightly to share during winter holidays and travels.',
    ],
  ),
];
