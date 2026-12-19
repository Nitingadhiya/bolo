import 'package:flutter/widgets.dart' show IconData;
import 'package:flutter/material.dart' show Icons;

import 'language.dart';

// Every word the children hear lives in this file, so a native speaker can
// check all of it in one place. Latin spellings are what text-to-speech reads
// when the phone has no Gujarati or Hindi voice.
//
// IMPORTANT: have a native Gujarati and Hindi speaker review this file before
// testing with families. Clip keys name the files a voice artist records
// (see docs/voice_script.md).

class GameColor {
  const GameColor(this.id, this.argb, this.dark, this.ink, this.name);

  final String id;

  /// Balloon fill.
  final int argb;

  /// Knot and shading.
  final int dark;

  /// Text colour with enough contrast on white.
  final int ink;
  final Phrase name;
}

const gameColors = <GameColor>[
  GameColor(
    'red',
    0xFFF2545B,
    0xFFD94048,
    0xFFC2413F,
    Phrase(
      gu: Say('લાલ', 'laal', clip: 'color_red'),
      hi: Say('लाल', 'laal', clip: 'color_red'),
      en: Say('red', 'red', clip: 'color_red'),
    ),
  ),
  GameColor(
    'blue',
    0xFF4C8DF6,
    0xFF3B76D8,
    0xFF2C5FB3,
    Phrase(
      gu: Say('વાદળી', 'vaadli', clip: 'color_blue'),
      hi: Say('नीला', 'neela', clip: 'color_blue'),
      en: Say('blue', 'blue', clip: 'color_blue'),
    ),
  ),
  GameColor(
    'yellow',
    0xFFFFC94A,
    0xFFE8B030,
    0xFF8A5F00,
    Phrase(
      gu: Say('પીળો', 'peelo', clip: 'color_yellow'),
      hi: Say('पीला', 'peela', clip: 'color_yellow'),
      en: Say('yellow', 'yellow', clip: 'color_yellow'),
    ),
  ),
  GameColor(
    'green',
    0xFF5CC08A,
    0xFF45A673,
    0xFF2F7A3E,
    Phrase(
      gu: Say('લીલો', 'leelo', clip: 'color_green'),
      hi: Say('हरा', 'hara', clip: 'color_green'),
      en: Say('green', 'green', clip: 'color_green'),
    ),
  ),
  GameColor(
    'purple',
    0xFFB57BF2,
    0xFF9C62DB,
    0xFF7A3FC0,
    Phrase(
      gu: Say('જાંબલી', 'jaambli', clip: 'color_purple'),
      hi: Say('बैंगनी', 'baingani', clip: 'color_purple'),
      en: Say('purple', 'purple', clip: 'color_purple'),
    ),
  ),
  GameColor(
    'orange',
    0xFFFF9F43,
    0xFFE8862A,
    0xFFA84F00,
    Phrase(
      gu: Say('નારંગી', 'naarangi', clip: 'color_orange'),
      hi: Say('नारंगी', 'naarangi', clip: 'color_orange'),
      en: Say('orange', 'orange', clip: 'color_orange'),
    ),
  ),
  GameColor(
    'pink',
    0xFFFF8FC0,
    0xFFE872A6,
    0xFFB03272,
    Phrase(
      gu: Say('ગુલાબી', 'gulaabi', clip: 'color_pink'),
      hi: Say('गुलाबी', 'gulaabi', clip: 'color_pink'),
      en: Say('pink', 'pink', clip: 'color_pink'),
    ),
  ),
  GameColor(
    'brown',
    0xFFA9744F,
    0xFF8C5C3B,
    0xFF7A4A2A,
    Phrase(
      gu: Say('કથ્થઈ', 'katthai', clip: 'color_brown'),
      hi: Say('भूरा', 'bhoora', clip: 'color_brown'),
      en: Say('brown', 'brown', clip: 'color_brown'),
    ),
  ),
];

enum ShapeKind { circle, square, triangle, star }

const shapeNames = <ShapeKind, Phrase>{
  ShapeKind.circle: Phrase(
    gu: Say('ગોળ', 'gol', clip: 'shape_circle'),
    hi: Say('गोल', 'gol', clip: 'shape_circle'),
    en: Say('circle', 'circle', clip: 'shape_circle'),
  ),
  ShapeKind.square: Phrase(
    gu: Say('ચોરસ', 'choras', clip: 'shape_square'),
    hi: Say('चौकोर', 'chaukor', clip: 'shape_square'),
    en: Say('square', 'square', clip: 'shape_square'),
  ),
  ShapeKind.triangle: Phrase(
    gu: Say('ત્રિકોણ', 'trikon', clip: 'shape_triangle'),
    hi: Say('त्रिकोण', 'trikon', clip: 'shape_triangle'),
    en: Say('triangle', 'triangle', clip: 'shape_triangle'),
  ),
  ShapeKind.star: Phrase(
    gu: Say('તારો', 'taaro', clip: 'shape_star'),
    hi: Say('तारा', 'taara', clip: 'shape_star'),
    en: Say('star', 'star', clip: 'shape_star'),
  ),
};

/// Numbers 0 to 10.
const numberNames = <Phrase>[
  Phrase(gu: Say('શૂન્ય', 'shunya'), hi: Say('शून्य', 'shoonya'), en: Say('zero', 'zero')),
  Phrase(
    gu: Say('એક', 'ek', clip: 'num_1'),
    hi: Say('एक', 'ek', clip: 'num_1'),
    en: Say('one', 'one', clip: 'num_1'),
  ),
  Phrase(
    gu: Say('બે', 'be', clip: 'num_2'),
    hi: Say('दो', 'do', clip: 'num_2'),
    en: Say('two', 'two', clip: 'num_2'),
  ),
  Phrase(
    gu: Say('ત્રણ', 'tran', clip: 'num_3'),
    hi: Say('तीन', 'teen', clip: 'num_3'),
    en: Say('three', 'three', clip: 'num_3'),
  ),
  Phrase(
    gu: Say('ચાર', 'chaar', clip: 'num_4'),
    hi: Say('चार', 'chaar', clip: 'num_4'),
    en: Say('four', 'four', clip: 'num_4'),
  ),
  Phrase(
    gu: Say('પાંચ', 'paanch', clip: 'num_5'),
    hi: Say('पाँच', 'paanch', clip: 'num_5'),
    en: Say('five', 'five', clip: 'num_5'),
  ),
  Phrase(
    gu: Say('છ', 'chha', clip: 'num_6'),
    hi: Say('छह', 'chhah', clip: 'num_6'),
    en: Say('six', 'six', clip: 'num_6'),
  ),
  Phrase(
    gu: Say('સાત', 'saat', clip: 'num_7'),
    hi: Say('सात', 'saat', clip: 'num_7'),
    en: Say('seven', 'seven', clip: 'num_7'),
  ),
  Phrase(
    gu: Say('આઠ', 'aath', clip: 'num_8'),
    hi: Say('आठ', 'aath', clip: 'num_8'),
    en: Say('eight', 'eight', clip: 'num_8'),
  ),
  Phrase(
    gu: Say('નવ', 'nav', clip: 'num_9'),
    hi: Say('नौ', 'nau', clip: 'num_9'),
    en: Say('nine', 'nine', clip: 'num_9'),
  ),
  Phrase(
    gu: Say('દસ', 'das', clip: 'num_10'),
    hi: Say('दस', 'das', clip: 'num_10'),
    en: Say('ten', 'ten', clip: 'num_10'),
  ),
];

enum FruitKind { mango, banana }

const fruitNames = <FruitKind, Phrase>{
  FruitKind.mango: Phrase(
    gu: Say('કેરી', 'keri', clip: 'fruit_mango'),
    hi: Say('आम', 'aam', clip: 'fruit_mango'),
    en: Say('mango', 'mango', clip: 'fruit_mango'),
  ),
  FruitKind.banana: Phrase(
    gu: Say('કેળું', 'kelu', clip: 'fruit_banana'),
    hi: Say('केला', 'kela', clip: 'fruit_banana'),
    en: Say('banana', 'banana', clip: 'fruit_banana'),
  ),
};

const howManyFruit = <FruitKind, Phrase>{
  FruitKind.mango: Phrase(
    gu: Say('કેટલી કેરી છે?', 'Ketli keri chhe?', clip: 'ask_mango'),
    hi: Say('कितने आम हैं?', 'Kitne aam hain?', clip: 'ask_mango'),
    en: Say('How many mangoes?', 'How many mangoes?', clip: 'ask_mango'),
  ),
  FruitKind.banana: Phrase(
    gu: Say('કેટલાં કેળાં છે?', 'Ketlaan kelaan chhe?', clip: 'ask_banana'),
    hi: Say('कितने केले हैं?', 'Kitne kele hain?', clip: 'ask_banana'),
    en: Say('How many bananas?', 'How many bananas?', clip: 'ask_banana'),
  ),
};

const tapEachToCount = Phrase(
  gu: Say('દરેકને દબાવીને ગણો', 'Darek ne dabaavi ne gano', clip: 'tap_to_count'),
  hi: Say('हर एक को दबाकर गिनो', 'Har ek ko dabaakar gino', clip: 'tap_to_count'),
  en: Say('Tap each one to count', 'Tap each one to count', clip: 'tap_to_count'),
);

/// "(colour) balloon, tap it": the colour word comes first in Gujarati and Hindi.
const balloonTapWords = Phrase(
  gu: Say('ફુગ્ગો દબાવો', 'fuggo dabaavo', clip: 'tap_balloon'),
  hi: Say('गुब्बारा दबाओ', 'gubbaara dabaao', clip: 'tap_balloon'),
  en: Say('balloon', 'balloon', clip: 'tap_balloon'),
);

const putShapesHome = Phrase(
  gu: Say('દરેક આકારને તેના ઘરમાં મૂકો', 'Darek aakaar ne tena ghar ma mooko', clip: 'shapes_home'),
  hi: Say('हर आकार को उसके घर में रखो', 'Har aakaar ko uske ghar mein rakho', clip: 'shapes_home'),
  en: Say('Put each shape in its home', 'Put each shape in its home', clip: 'shapes_home'),
);

const moreShapes = Phrase(
  gu: Say('હજુ આકાર!', 'Haju aakaar!', clip: 'more_shapes'),
  hi: Say('और आकार!', 'Aur aakaar!', clip: 'more_shapes'),
  en: Say('More shapes!', 'More shapes!', clip: 'more_shapes'),
);

const praises = <Phrase>[
  Phrase(
    gu: Say('શાબાશ!', 'Shaabaash!', clip: 'praise_1'),
    hi: Say('शाबाश!', 'Shaabaash!', clip: 'praise_1'),
    en: Say('Great job!', 'Great job!', clip: 'praise_1'),
  ),
  Phrase(
    gu: Say('ખૂબ સરસ!', 'Khoob saras!', clip: 'praise_2'),
    hi: Say('बहुत बढ़िया!', 'Bahut badhiya!', clip: 'praise_2'),
    en: Say('Well done!', 'Well done!', clip: 'praise_2'),
  ),
  Phrase(
    gu: Say('વાહ!', 'Vaah!', clip: 'praise_3'),
    hi: Say('वाह!', 'Vaah!', clip: 'praise_3'),
    en: Say('Hooray!', 'Hooray!', clip: 'praise_3'),
  ),
];

const tryAgain = Phrase(
  gu: Say('ફરી કરો!', 'Fari karo!', clip: 'try_again'),
  hi: Say('फिर से करो!', 'Phir se karo!', clip: 'try_again'),
  en: Say('Try again!', 'Try again!', clip: 'try_again'),
);

const roundDone = Phrase(
  gu: Say('શાબાશ! હવે સ્ટીકર લો!', 'Shaabaash! Have sticker lo!', clip: 'round_done'),
  hi: Say('शाबाश! अब स्टिकर लो!', 'Shaabaash! Ab sticker lo!', clip: 'round_done'),
  en: Say('You did it! Let us get your sticker!', 'You did it! Let us get your sticker!', clip: 'round_done'),
);

const mithuHello = Phrase(
  gu: Say('નમસ્તે! હું મીઠુ છું. ચાલો રમીએ!', 'Namaste! Hu Mithu chhu. Chaalo ramiye!', clip: 'hello'),
  hi: Say('नमस्ते! मैं मिट्ठू हूँ। चलो खेलें!', 'Namaste! Main Mitthu hoon. Chalo khelein!', clip: 'hello'),
  en: Say('Hi! I am Mithu. Let us play!', 'Hi! I am Mithu. Let us play!', clip: 'hello'),
);

const newSticker = Phrase(
  gu: Say('નવું સ્ટીકર!', 'Navu sticker!', clip: 'new_sticker'),
  hi: Say('नया स्टिकर!', 'Naya sticker!', clip: 'new_sticker'),
  en: Say('A new sticker!', 'A new sticker!', clip: 'new_sticker'),
);

const playToWin = Phrase(
  gu: Say('રમો અને વધુ સ્ટીકર જીતો!', 'Ramo ane vadhu sticker jeeto!', clip: 'play_to_win'),
  hi: Say('खेलो और और स्टिकर जीतो!', 'Khelo aur aur sticker jeeto!', clip: 'play_to_win'),
  en: Say('Play a game to win more stickers!', 'Play a game to win more stickers!', clip: 'play_to_win'),
);

const tapToPlay = Phrase(
  gu: Say('રમવા દબાવો', 'Ramva dabaavo'),
  hi: Say('खेलने के लिए दबाओ', 'Khelne ke liye dabaao'),
  en: Say('Tap to play', 'Tap to play'),
);

const getSticker = Phrase(
  gu: Say('સ્ટીકર લો', 'Sticker lo'),
  hi: Say('स्टिकर लो', 'Sticker lo'),
  en: Say('Get my sticker', 'Get my sticker'),
);

const playAgain = Phrase(gu: Say('ફરી રમો', 'Fari ramo'), hi: Say('फिर से खेलो', 'Phir se khelo'), en: Say('Play again', 'Play again'));

const playMore = Phrase(gu: Say('હજુ રમો', 'Haju ramo'), hi: Say('और खेलो', 'Aur khelo'), en: Say('Play more', 'Play more'));

const myStickers = Phrase(
  gu: Say('મારાં સ્ટીકર', 'Maaraan sticker', clip: 'my_stickers'),
  hi: Say('मेरे स्टिकर', 'Mere sticker', clip: 'my_stickers'),
  en: Say('My stickers', 'My stickers', clip: 'my_stickers'),
);

class StickerDef {
  const StickerDef(this.id, this.icon, this.argb, this.name);

  final String id;

  /// Material icon drawn as the sticker art.
  final IconData icon;
  final int argb;
  final Phrase name;
}

/// The 24 stickers of the sticker book (FR-12).
const stickers = <StickerDef>[
  StickerDef('sun', Icons.wb_sunny, 0xFFFFB020, Phrase(gu: Say('સૂરજ', 'suraj'), hi: Say('सूरज', 'suraj'), en: Say('sun', 'sun'))),
  StickerDef('heart', Icons.favorite, 0xFFF2545B, Phrase(gu: Say('દિલ', 'dil'), hi: Say('दिल', 'dil'), en: Say('heart', 'heart'))),
  StickerDef(
    'drop',
    Icons.water_drop,
    0xFF4C8DF6,
    Phrase(gu: Say('ટીપું', 'tipu'), hi: Say('बूँद', 'boond'), en: Say('raindrop', 'raindrop')),
  ),
  StickerDef('leaf', Icons.eco, 0xFF3E9B52, Phrase(gu: Say('પાંદડું', 'paandadu'), hi: Say('पत्ता', 'patta'), en: Say('leaf', 'leaf'))),
  StickerDef('star', Icons.star, 0xFFB57BF2, Phrase(gu: Say('તારો', 'taaro'), hi: Say('तारा', 'taara'), en: Say('star', 'star'))),
  StickerDef(
    'flower',
    Icons.local_florist,
    0xFFFF9F43,
    Phrase(gu: Say('ફૂલ', 'phool'), hi: Say('फूल', 'phool'), en: Say('flower', 'flower')),
  ),
  StickerDef('cloud', Icons.cloud, 0xFF7FB3FF, Phrase(gu: Say('વાદળ', 'vaadal'), hi: Say('बादल', 'baadal'), en: Say('cloud', 'cloud'))),
  StickerDef(
    'moon',
    Icons.nightlight_round,
    0xFF4A5670,
    Phrase(gu: Say('ચાંદો', 'chaando'), hi: Say('चाँद', 'chaand'), en: Say('moon', 'moon')),
  ),
  StickerDef('dog', Icons.pets, 0xFFA9744F, Phrase(gu: Say('કૂતરો', 'kutro'), hi: Say('कुत्ता', 'kutta'), en: Say('dog', 'dog'))),
  StickerDef('cake', Icons.cake, 0xFFFF8FC0, Phrase(gu: Say('કેક', 'cake'), hi: Say('केक', 'cake'), en: Say('cake', 'cake'))),
  StickerDef(
    'music',
    Icons.music_note,
    0xFF7A3FC0,
    Phrase(gu: Say('સંગીત', 'sangeet'), hi: Say('संगीत', 'sangeet'), en: Say('music', 'music')),
  ),
  StickerDef(
    'rocket',
    Icons.rocket_launch,
    0xFFF2545B,
    Phrase(gu: Say('રોકેટ', 'rocket'), hi: Say('रॉकेट', 'rocket'), en: Say('rocket', 'rocket')),
  ),
  StickerDef(
    'umbrella',
    Icons.beach_access,
    0xFF4C8DF6,
    Phrase(gu: Say('છત્રી', 'chhatri'), hi: Say('छाता', 'chhaata'), en: Say('umbrella', 'umbrella')),
  ),
  StickerDef(
    'bicycle',
    Icons.pedal_bike,
    0xFF5CC08A,
    Phrase(gu: Say('સાઇકલ', 'cycle'), hi: Say('साइकिल', 'cycle'), en: Say('bicycle', 'bicycle')),
  ),
  StickerDef('car', Icons.directions_car, 0xFFFF9F43, Phrase(gu: Say('ગાડી', 'gaadi'), hi: Say('गाड़ी', 'gaadi'), en: Say('car', 'car'))),
  StickerDef('boat', Icons.sailing, 0xFF2C5FB3, Phrase(gu: Say('હોડી', 'hodi'), hi: Say('नाव', 'naav'), en: Say('boat', 'boat'))),
  StickerDef(
    'plane',
    Icons.flight,
    0xFF7FB3FF,
    Phrase(gu: Say('વિમાન', 'vimaan'), hi: Say('हवाई जहाज़', 'havaai jahaaz'), en: Say('plane', 'plane')),
  ),
  StickerDef('tree', Icons.park, 0xFF3E9B52, Phrase(gu: Say('ઝાડ', 'jhaad'), hi: Say('पेड़', 'ped'), en: Say('tree', 'tree'))),
  StickerDef(
    'icecream',
    Icons.icecream,
    0xFFFF8FC0,
    Phrase(gu: Say('આઇસક્રીમ', 'icecream'), hi: Say('आइसक्रीम', 'icecream'), en: Say('ice cream', 'ice cream')),
  ),
  StickerDef(
    'cookie',
    Icons.cookie,
    0xFFA9744F,
    Phrase(gu: Say('બિસ્કિટ', 'biscuit'), hi: Say('बिस्कुट', 'biscuit'), en: Say('cookie', 'cookie')),
  ),
  StickerDef(
    'bee',
    Icons.emoji_nature,
    0xFFE8B030,
    Phrase(gu: Say('મધમાખી', 'madhmaakhi'), hi: Say('मधुमक्खी', 'madhumakkhi'), en: Say('bee', 'bee')),
  ),
  StickerDef(
    'rabbit',
    Icons.cruelty_free,
    0xFFB57BF2,
    Phrase(gu: Say('સસલું', 'saslu'), hi: Say('खरगोश', 'khargosh'), en: Say('rabbit', 'rabbit')),
  ),
  StickerDef('ball', Icons.sports_soccer, 0xFF1F2A44, Phrase(gu: Say('દડો', 'dado'), hi: Say('गेंद', 'gend'), en: Say('ball', 'ball'))),
  StickerDef('toy', Icons.toys, 0xFFF2545B, Phrase(gu: Say('રમકડું', 'ramakdu'), hi: Say('खिलौना', 'khilauna'), en: Say('toy', 'toy'))),
];

// ---------------------------------------------------------------------------
// Word Hunt, Memory Match, the daily gift, Mithu's tree and break time.

/// "Where is ...?" comes after the word in Gujarati and Hindi.
const whereIs = Phrase(
  gu: Say('ક્યાં છે?', 'kyaan chhe?', clip: 'where_is'),
  hi: Say('कहाँ है?', 'kahaan hai?', clip: 'where_is'),
  en: Say('Where is the', 'Where is the', clip: 'where_is'),
);

const findPairs = Phrase(
  gu: Say('જોડી શોધો', 'Jodi shodho', clip: 'find_pairs'),
  hi: Say('जोड़ी ढूँढो', 'Jodi dhoondho', clip: 'find_pairs'),
  en: Say('Find the pairs', 'Find the pairs', clip: 'find_pairs'),
);

const giftForYou = Phrase(
  gu: Say('તમારા માટે ભેટ!', 'Tamaara maate bhet!', clip: 'gift'),
  hi: Say('तुम्हारे लिए तोहफ़ा!', 'Tumhaare liye tohfa!', clip: 'gift'),
  en: Say('A gift for you!', 'A gift for you!', clip: 'gift'),
);

const todaysWord = Phrase(
  gu: Say('આજનો શબ્દ', 'Aajno shabd', clip: 'todays_word'),
  hi: Say('आज का शब्द', 'Aaj ka shabd', clip: 'todays_word'),
  en: Say("Today's word", "Today's word", clip: 'todays_word'),
);

const newHat = Phrase(
  gu: Say('નવી ટોપી!', 'Navi topi!', clip: 'new_hat'),
  hi: Say('नई टोपी!', 'Nayi topi!', clip: 'new_hat'),
  en: Say('A new hat!', 'A new hat!', clip: 'new_hat'),
);

const mithuTree = Phrase(
  gu: Say('મીઠુનું ઝાડ', 'Mithu nu jhaad', clip: 'mithu_tree'),
  hi: Say('मिट्ठू का पेड़', 'Mitthu ka ped', clip: 'mithu_tree'),
  en: Say("Mithu's tree", "Mithu's tree", clip: 'mithu_tree'),
);

const mithuSleepy = Phrase(
  gu: Say('મીઠુને ઊંઘ આવે છે. પછી રમીએ!', 'Mithu ne ungh aave chhe. Pachhi ramiye!', clip: 'sleepy'),
  hi: Say('मिट्ठू को नींद आ रही है। बाद में खेलेंगे!', 'Mitthu ko neend aa rahi hai. Baad mein khelenge!', clip: 'sleepy'),
  en: Say('Mithu is sleepy. Let us play later!', 'Mithu is sleepy. Let us play later!', clip: 'sleepy'),
);

class HatDef {
  const HatDef(this.id, this.name);

  final String id;
  final String name;
}

/// Hats Mithu earns: one for every 5 rounds played.
const hats = <HatDef>[
  HatDef('party', 'Party hat'),
  HatDef('crown', 'Crown'),
  HatDef('flower', 'Flower'),
  HatDef('cap', 'Cap'),
  HatDef('pagdi', 'Pagdi'),
  HatDef('shades', 'Sunglasses'),
];

const roundsPerHat = 5;

/// The word of the day, the same for everyone on a given date.
StickerDef wordOfTheDay(DateTime day) {
  final days = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026, 1, 1)).inDays;
  return stickers[days % stickers.length];
}

// ---------------------------------------------------------------------------
// Letter Match, Odd One Out and Sort the Baskets.

const matchLetters = Phrase(
  gu: Say('અક્ષરને ચિત્ર સાથે જોડો', 'Akshar ne chitra saathe jodo', clip: 'match_letters'),
  hi: Say('अक्षर को चित्र से मिलाओ', 'Akshar ko chitra se milaao', clip: 'match_letters'),
  en: Say('Match each letter to a picture', 'Match each letter to a picture', clip: 'match_letters'),
);

const whichIsDifferent = Phrase(
  gu: Say('કયું અલગ છે?', 'Kayu alag chhe?', clip: 'which_different'),
  hi: Say('कौन सा अलग है?', 'Kaun sa alag hai?', clip: 'which_different'),
  en: Say('Which one is different?', 'Which one is different?', clip: 'which_different'),
);

const sortByColour = Phrase(
  gu: Say('દરેક રમકડું એ જ રંગની ટોપલીમાં મૂકો', 'Darek ramakdu e j rang ni topli ma mooko', clip: 'sort_colour'),
  hi: Say('हर खिलौना उसी रंग की टोकरी में रखो', 'Har khilauna usi rang ki tokri mein rakho', clip: 'sort_colour'),
  en: Say('Put each toy in the basket of the same colour', 'Put each toy in the basket of the same colour', clip: 'sort_colour'),
);

/// The first letter of a word as children learn it: the first consonant or
/// vowel in Gujarati and Hindi (vowel signs dropped), the capital in English.
String firstLetter(Say word, AppLanguage lang) {
  final first = String.fromCharCode(word.text.runes.first);
  return lang == AppLanguage.english ? first.toUpperCase() : first;
}

/// How the first letter is read aloud in Latin letters, for text-to-speech
/// without a Gujarati or Hindi voice.
String firstLetterLatin(Say word) => word.latin.substring(0, 1).toUpperCase();
