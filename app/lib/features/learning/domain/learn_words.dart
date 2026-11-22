/// The words on the learning cards, in English and Thai. These are card
/// content (like the words in a book), not app interface text: the interface
/// text stays in the l10n files.
const Map<String, (String en, String th)> learnWords = {
  // pictures
  'apple': ('apple', 'แอปเปิ้ล'),
  'ball': ('ball', 'ลูกบอล'),
  'balloon': ('balloon', 'ลูกโป่ง'),
  'banana': ('banana', 'กล้วย'),
  'bed': ('bed', 'เตียง'),
  'bee': ('bee', 'ผึ้ง'),
  'bike': ('bike', 'จักรยาน'),
  'boat': ('boat', 'เรือ'),
  'box': ('box', 'กล่อง'),
  'bug': ('bug', 'แมลง'),
  'bus': ('bus', 'รถเมล์'),
  'cake': ('cake', 'เค้ก'),
  'car': ('car', 'รถ'),
  'cat': ('cat', 'แมว'),
  'cherry': ('cherry', 'เชอร์รี่'),
  'clock': ('clock', 'นาฬิกา'),
  'cloud': ('cloud', 'เมฆ'),
  'cup': ('cup', 'แก้ว'),
  'dog': ('dog', 'หมา'),
  'door': ('door', 'ประตู'),
  'egg': ('egg', 'ไข่'),
  'fan': ('fan', 'พัดลม'),
  'fish': ('fish', 'ปลา'),
  'flower': ('flower', 'ดอกไม้'),
  'grapes': ('grapes', 'องุ่น'),
  'hat': ('hat', 'หมวก'),
  'heart-red': ('heart', 'หัวใจ'),
  'house': ('house', 'บ้าน'),
  'key': ('key', 'กุญแจ'),
  'kite': ('kite', 'ว่าว'),
  'leaf': ('leaf', 'ใบไม้'),
  'log': ('log', 'ท่อนไม้'),
  'moon': ('moon', 'ดวงจันทร์'),
  'net': ('net', 'สวิง'),
  'mop': ('mop', 'ไม้ถูพื้น'),
  'pear': ('pear', 'ลูกแพร์'),
  'pen': ('pen', 'ปากกา'),
  'pig': ('pig', 'หมู'),
  'pizza': ('pizza', 'พิซซ่า'),
  'pot': ('pot', 'หม้อ'),
  'shirt': ('shirt', 'เสื้อ'),
  'shoe': ('shoe', 'รองเท้า'),
  'sock': ('sock', 'ถุงเท้า'),
  'sun': ('sun', 'ดวงอาทิตย์'),
  'top': ('top', 'ลูกข่าง'),
  'tree': ('tree', 'ต้นไม้'),
  'van': ('van', 'รถตู้'),
  'wand': ('star wand', 'คทาดาว'),
  'web': ('web', 'ใยแมงมุม'),
  'window': ('window', 'หน้าต่าง'),
  'owl': ('owl', 'นกฮูก'),
  // shapes
  'circle': ('circle', 'วงกลม'),
  'square': ('square', 'สี่เหลี่ยมจัตุรัส'),
  'triangle': ('triangle', 'สามเหลี่ยม'),
  'rectangle': ('rectangle', 'สี่เหลี่ยมผืนผ้า'),
  'oval': ('oval', 'วงรี'),
  'star': ('star', 'ดาว'),
  'heart': ('heart', 'หัวใจ'),
  'diamond': ('diamond', 'สี่เหลี่ยมขนมเปียกปูน'),
  // groups (sorting)
  'fruit': ('fruit', 'ผลไม้'),
  'animals': ('animals', 'สัตว์'),
  'clothes': ('clothes', 'เสื้อผ้า'),
  'sky': ('sky', 'ท้องฟ้า'),
  'things that go': ('things that go', 'ยานพาหนะ'),
};

/// The word for a picture, shape or group, in [lang] ('th' or 'en').
String learnWord(String key, String lang) {
  final w = learnWords[key];
  if (w == null) return key;
  return lang == 'th' ? w.$2 : w.$1;
}

/// The asset of a card picture. The owl is the binder's own drawing.
String learnPicAsset(String name) => name == 'owl' ? 'animal-owl' : 'lc-$name';
