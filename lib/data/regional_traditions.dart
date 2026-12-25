import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RegionalFood {
  const RegionalFood({
    required this.name,
    required this.method,
    required this.description,
  });

  final String name;
  final String method;
  final String description;
}

class IndianRegion {
  const IndianRegion({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.culturalDescription,
    required this.climateNote,
    required this.recommendedMethod,
    required this.imageAsset,
    required this.accentColor,
    required this.signatureFoods,
  });

  final String id;
  final String name;
  final String subtitle;
  final String culturalDescription;
  final String climateNote;
  final String recommendedMethod;
  final String imageAsset;
  final Color accentColor;
  final List<RegionalFood> signatureFoods;
}

const List<IndianRegion> kIndianRegions = <IndianRegion>[
  IndianRegion(
    id: 'tamil-nadu',
    name: 'Tamil Nadu',
    subtitle: 'Sun-dried vathal, mor milagai & aged mango thokku',
    culturalDescription:
        'Tamil Nadu’s summer courtyards come alive with trays of sun-cured vegetables, lentil crisps, and spice-rubbed mango pickles. Rooted in temple cuisine and agrarian rhythm, these pantry staples bridge the fierce summer heat and the monsoon months with bold tamarind, fenugreek, and sesame oil flavors.',
    climateNote:
        'Intense dry summers make solar drying ideal for preparing year-round stocks of vathal, vadagam, and crisp sun-cured chilies.',
    recommendedMethod: 'Drying',
    imageAsset: 'assets/images/method_drying.jpg',
    accentColor: AppColors.terracotta,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Mor Milagai',
        method: 'Drying',
        description:
            'Green chilies soaked in salted buttermilk and sun-dried until crisp, then fried alongside curd rice.',
      ),
      RegionalFood(
        name: 'Vathal & Vadagam',
        method: 'Drying',
        description:
            'Sun-dehydrated turkey berry, bitter gourd, and seasoned shallot-spice balls used to flavor sambar and kuzhambu.',
      ),
      RegionalFood(
        name: 'Mango Thokku',
        method: 'Pickling',
        description:
            'Slow-cooked grated raw mango preserved in gingelly oil, mustard, chili, and roasted fenugreek.',
      ),
    ],
  ),
  IndianRegion(
    id: 'kerala',
    name: 'Kerala',
    subtitle: 'Brined uppumanga, kondattam & coastal pickles',
    culturalDescription:
        'Surrounded by the Arabian Sea, backwaters, and spice hills, Kerala’s preservation heritage blends salt, sour kokum (kudampuli), coconut oil, and sun curing. Ceramic bharanis (glazed jars) filled with brined green mangoes are cherished centerpieces of traditional Onam feasts and monsoon meals.',
    climateNote:
        'Heavy monsoons encouraged airtight ceramic jars, heavy brining, smoking, and acid-rich preservation using kudampuli and vinegar.',
    recommendedMethod: 'Pickling',
    imageAsset: 'assets/images/method_pickling.jpg',
    accentColor: AppColors.forestGreen,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Uppumanga',
        method: 'Pickling',
        description:
            'Whole tender mangoes preserved in saturated brine inside traditional stoneware bharani jars.',
      ),
      RegionalFood(
        name: 'Kondattam',
        method: 'Drying',
        description:
            'Thinly sliced vegetables or curd-soaked chilies dried before the monsoon for crisp frying later.',
      ),
      RegionalFood(
        name: 'Kudampuli (Malabar Tamarind)',
        method: 'Smoking',
        description:
            'Rinds of Garcinia gummi-gutta smoked and dried to lend tangy depth to coastal fish curries.',
      ),
    ],
  ),
  IndianRegion(
    id: 'karnataka',
    name: 'Karnataka',
    subtitle: 'Uppinakayi, sandige crisps & Malnad kokum syrups',
    culturalDescription:
        'From coastal Udupi and the misty Western Ghats of Malnad to the plateaus of Mysuru, Karnataka balances cooling sweet-sour preserves with fiery seasonal pickles. Preparing sandige and happala on sunlit terraces remains a proud multi-generational family tradition.',
    climateNote:
        'Distinct coastal, hill, and dry-plateau zones fostered an extraordinary range—from smoked spices to crisp grain-and-lentil wafers.',
    recommendedMethod: 'Curing',
    imageAsset: 'assets/images/cat_traditional_snacks.jpg',
    accentColor: AppColors.antiqueGoldMuted,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Midi Uppinakayi',
        method: 'Pickling',
        description:
            'Tiny fragrant wild mangoes cured whole in salt, roasted mustard, and red chili paste.',
      ),
      RegionalFood(
        name: 'Sandige & Happala',
        method: 'Drying',
        description:
            'Sun-dried rice, ash gourd, or lentil crisps shaped by hand on clean cotton sheets.',
      ),
      RegionalFood(
        name: 'Punarpuli (Kokum) Concentrate',
        method: 'Curing',
        description:
            'Sun-matured kokum petals cured with sugar or salt for refreshing summer drinks and curries.',
      ),
    ],
  ),
  IndianRegion(
    id: 'andhra-pradesh',
    name: 'Andhra Pradesh',
    subtitle: 'Fiery avakaya, gongura pickle & vadiyalu',
    culturalDescription:
        'Andhra Pradesh is celebrated across India for bold, long-keeping pickles crafted with generous mustard powder, sun-dried Guntur chilies, garlic, and cold-pressed sesame oil. Each summer, families open new jars of avakaya and gongura as shared gifts for relatives near and far.',
    climateNote:
        'Abundant summer sun and prized regional chili varieties yield robust oil-and-spice pickles capable of keeping for a full year.',
    recommendedMethod: 'Pickling',
    imageAsset: 'assets/images/featured_fermentation.jpg',
    accentColor: AppColors.terracottaDark,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Avakaya',
        method: 'Pickling',
        description:
            'Firm raw mango cubes tossed with ground mustard seed, chili powder, salt, garlic, and sesame oil.',
      ),
      RegionalFood(
        name: 'Gongura Pachadi',
        method: 'Pickling',
        description:
            'Tangy sorrel leaves sautéed and preserved with tempered garlic, cumin, and roasted red chilies.',
      ),
      RegionalFood(
        name: 'Vadiyalu',
        method: 'Drying',
        description:
            'Spiced rice, sago, or black-gram wafers sun-dried until translucent and crisp.',
      ),
    ],
  ),
  IndianRegion(
    id: 'west-india',
    name: 'Gujarat & Rajasthan',
    subtitle: 'Ker sangri, sweet gol keri & sun-dried papads',
    culturalDescription:
        'In arid desert landscapes and fertile coastal plains, ingenuity turned wild berries, bean pods, and seasonal mangoes into enduring delicacies. Balancing sweet jaggery, sour lime, and warming spices, western Indian preserves reflect resourceful desert hospitality.',
    climateNote:
        'Low humidity and bright sunshine allow wild desert flora like ker and sangri to dry cleanly for year-round cooking.',
    recommendedMethod: 'Drying',
    imageAsset: 'assets/images/welcome_heritage_bg.jpg',
    accentColor: AppColors.antiqueGold,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Ker Sangri',
        method: 'Drying',
        description:
            'Foraged desert berries and slender bean pods dried in the sun and rehydrated with spices.',
      ),
      RegionalFood(
        name: 'Gol Keri',
        method: 'Curing',
        description:
            'Sweet-and-tangy Gujarati mango pickle gently cured with grated jaggery, fenugreek, and chili.',
      ),
      RegionalFood(
        name: 'Chunda',
        method: 'Curing',
        description:
            'Shredded green mango slowly matured with sugar and spices under warm sunlight.',
      ),
    ],
  ),
  IndianRegion(
    id: 'northeast-himalayas',
    name: 'Northeast & Himalayan India',
    subtitle: 'Gundruk, bamboo shoots & smoked mountain cheeses',
    culturalDescription:
        'Across Sikkim, Assam, Nagaland, and the Himalayan foothills, fermentation and hearth smoking turn tender leafy greens, soybeans, milk, and bamboo shoots into deeply savory winter provisions rich in regional identity and microbial heritage.',
    climateNote:
        'Cool mountain air and long misty winters naturally favor slow fermentation and gentle wood-smoking beside the family hearth.',
    recommendedMethod: 'Fermenting',
    imageAsset: 'assets/images/method_smoking.jpg',
    accentColor: AppColors.forestGreenSoft,
    signatureFoods: <RegionalFood>[
      RegionalFood(
        name: 'Gundruk',
        method: 'Fermenting',
        description:
            'Leafy mustard and radish greens fermented anaerobically, then sun-dried for hearty soups.',
      ),
      RegionalFood(
        name: 'Khorisa (Bamboo Shoot)',
        method: 'Fermenting',
        description:
            'Tender young bamboo shoots fermented gently for tangy curries, chutneys, and pickles.',
      ),
      RegionalFood(
        name: 'Churpi',
        method: 'Smoking',
        description:
            'Traditional Himalayan milk curd pressed and air- or smoke-dried into long-keeping cheeses.',
      ),
    ],
  ),
];
