import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class QuranicVersesScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const QuranicVersesScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<QuranicVersesScreen> createState() => _QuranicVersesScreenState();
}

class _QuranicVersesScreenState extends State<QuranicVersesScreen> {
  bool _showUrdu = false;
  int _currentVerseIndex = 0;
  bool _isBookmarked = false;

  // Collection of Quranic verses with translations
  final List<Map<String, String>> _quranicVerses = [
    {
      'arabic': '۞ إِنَّ مَعَ الْعُسْرِ يُسْرًا ﴿٦﴾',
      'translation': 'Indeed, with hardship comes ease.',
      'reference': 'Surah Al-Inshirah 94:6',
      'urdu_translation': 'بے شک مشقت کے ساتھ آسانی ہے',
    },
    {
      'arabic': '۞ وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ ﴿٣﴾',
      'translation': 'And whoever relies upon Allah - then He is sufficient for him.',
      'reference': 'Surah At-Talaq 65:3',
      'urdu_translation': 'اور جو شخص اللہ پر بھروسہ کرتا ہے تو اللہ اس کے لیے کافی ہے',
    },
    {
      'arabic': '۞ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴿٢٨﴾',
      'translation': 'Indeed, by the remembrance of Allah do hearts find rest.',
      'reference': 'Surah Ar-Ra\'d 13:28',
      'urdu_translation': 'کیا اللہ کی یاد سے دلیں مستحکم نہیں ہوتیں؟',
    },
    {
      'arabic': '۞ وَاصْبِرْ نَفْسَكَ مَعَ الَّذِينَ يَدْعُونَ رَبَّهُم بِالْغَدَاةِ وَالْعَشِيِّ يُرِيدُونَ وَجْهَهُ ﴿١٩﴾',
      'translation': 'And patiently await your Lord with those who call upon their Lord in the morning and the evening, seeking His countenance.',
      'reference': 'Surah Al-Kahf 18:19',
      'urdu_translation': 'صبح اور شام کو اپنے رب کو پکارتے ہوئے ان لوگوں کے ساتھ صبر سے انتظار کرو جو اس کی رضا چاہتے ہیں',
    },
    {
      'arabic': '۞ وَمَن يَقْتَرِفْ حَطَأً أَوْ إِثْمًا ثُمَّ يَرْمِ بِهِ بَرِيئًا فَقَدِ احْتَمَلَ بُهْتَانًا وَإِثْمًا مُّبِينًا ﴿٢٢﴾',
      'translation': 'And whoever commits a sin or wrongs himself and then seeks forgiveness from Allah will find Allah Forgiving and Merciful.',
      'reference': 'Surah An-Nisa 4:112',
      'urdu_translation': 'اور جو شخص گناہ کرتا ہے یا اپنے آپ پر ظلم کرتا ہے پھر اللہ سے معافی مانگتا ہے تو اللہ معاف کرنے والا، بڑا مہربان ہے',
    },
    {
      'arabic': '۞ وَلَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا ﴿٤٦﴾',
      'translation': 'And do not grieve; indeed, Allah is with us.',
      'reference': 'Surah At-Tawbah 9:46',
      'urdu_translation': 'اور غم نہ کرو بے شک اللہ ہمارے ساتھ ہے',
    },
    {
      'arabic': '۞ وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ وَكِيلٌ ﴿١٧٣﴾',
      'translation': 'And whoever relies upon Allah - then He is sufficient for him, and He is a Trustee.',
      'reference': 'Surah At-Talaq 65:173',
      'urdu_translation': 'اور جو شخص اللہ پر بھروسہ کرتا ہے تو اللہ اس کے لیے کافی اور سند ہے',
    },
    {
      'arabic': '۞ وَسَيَجْعَلُ لَكَ رَبُّكَ حُسْنَ الْمَآبِ ﴿٥﴾',
      'translation': 'And your Lord will give you a good settlement.',
      'reference': 'Surah Ad-Duha 93:5',
      'urdu_translation': 'اور تمہارا رب تمہیں اچھا مقام عطا فرماۓ گا',
    },
    {
      'arabic': '۞ وَلَنَبْلُوَنَّكُم بِشَيْءٍ مِّنَ الْخَوْفِ وَالْجُوعِ وَنَقْصٍ مِّنَ الْأَمْوَالِ وَالْأَنفُسِ وَالثَّمَرَاتِ ۗ وَبَشِّرِ الصَّابِرِينَ ﴿٢٨﴾',
      'translation': 'And We will surely test you with something of fear and hunger and a loss of wealth and lives and fruits, but give good tidings to the patient.',
      'reference': 'Surah Al-Baqarah 2:155',
      'urdu_translation': 'اور ہم تمہیں ضرور کچھ خوف اور بhook اور مال و دولت، جان و نفس اور پھلوں کے نقصان سے آزمائیں گے، پس صابرین کو خوشخبری دو',
    },
    {
      'arabic': '۞ يَا أَيُّهَا الَّذِينَ آمَنُوا اسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ ۚ إِنَّ اللَّهَ مَعَ الصَّابِرِينَ ﴿٢٨﴾',
      'translation': 'O you who have believed, seek help through patience and prayer. Indeed, Allah is with the patient.',
      'reference': 'Surah Al-Baqarah 2:153',
      'urdu_translation': 'اے ایمان والو! صبر اور نماز کے ذریعے مدد حاصل کرو، بے شک اللہ صابرین کے ساتھ ہے',
    },
    // Additional verses for mental well-being
    {
      'arabic': '۞ أَفَمَنِ اتَّبَعَ رِضْوَانَ اللَّهِ كَمَن بَاءَ بِسَخَطٍ مِّنَ اللَّهِ وَمَأْوَاهُ جَهَنَّمُ ۚ وَبِئْسَ الْمَصِيرُ ﴿١٦﴾',
      'translation': 'Is he who follows the pleasure of Allah like him who has drawn upon himself the anger of Allah, and his refuge is Hell? And wretched is the destination.',
      'reference': 'Surah Al Imran 3:16',
      'urdu_translation': 'کیا اللہ کی رضامندی پر عمل کرنے والا اس شخص کی مثال ہے جس نے خود پر اللہ کا غضب برقرار رکھا ہے اور اس کی جگہ جہنم ہے؟ اور وہ برا مقام ہے',
    },
    {
      'arabic': '۞ وَالَّذِينَ صَبَرُوا ابْتِغَاءَ وَجْهِ رَبِّهِمْ وَأَقَامُوا الصَّلَاةَ وَأَنفَقُوا مِمَّا رَزَقْنَاهُمْ سِرًّا وَعَلَانِيَةً وَيَدْرَءُونَ بِالْحَسَنَةِ السَّيِّئَةَ أُولَٰئِكَ لَهُمْ عُقْبَى الدَّارِ ﴿٢٧﴾',
      'translation': 'And those who patiently seek the countenance of their Lord, and establish prayer, and spend from what We have provided them, secretly and publicly, and restrain evil with good - those will have the best abode.',
      'reference': 'Surah Ar-Ra\'d 13:17',
      'urdu_translation': 'اور جو لوگ صبر سے اپنے رب کی رضامندی کی خاطر کام کرتے ہیں اور نماز قائم کرتے ہیں اور جو کچھ ہم نے انہیں دیا ہے اس میں سے خرچ کرتے ہیں خصوصی طور پر اور علنی طور پر، اور برائی کو نیکی سے دور کرتے ہیں، ان کے لیے آخرت کا گھر ہے',
    },
    {
      'arabic': '۞ وَلَوْ شِئْنَا لَآتَيْنَا كُلَّ نَفْسٍ هُدَاهَا وَلَٰكِنْ حَقَّ الْقَوْلُ مِنِّي لَأَمْلَأَنَّ جَهَنَّمَ مِنَ الْجِنَّةِ وَالنَّاسِ أَجْمَعِينَ ﴿٢١٧﴾',
      'translation': 'And if We had willed, We could certainly have given every soul its guidance, but the word from Me shall come true: "I will surely fill Hell with jinn and men all together."',
      'reference': 'Surah As-Sajdah 32:117',
      'urdu_translation': 'اور اگر ہم چاہتے تو ہم ہر نفس کو ہدایت دے سکتے تھے لیکن میرا قول حق ہو گا: "میں ضرور جہنم کو جنوں اور لوگوں سب کے ساتھ بھر دوں گا"',
    },
    {
      'arabic': '۞ وَلَا تَكْرَهْهُمْ وَلَا تَحْزَنْ عَلَيْهِمْ وَتَدْعُو إِلَىٰ رَبِّكَ فِي الْحَكَمِ وَأَنتَ أَكْرَمُ الرَّاهِبِينَ ﴿٧٧﴾',
      'translation': 'And do not compel them and do not grieve over them, and call upon your Lord in humility for them. Indeed, you are more hopeful of receiving mercy than they are.',
      'reference': 'Surah Al-Qasas 28:77',
      'urdu_translation': 'اور انہیں مجبور مت کرو اور ان پر غم نہ کرو اور ان کے لیے اپنے رب کو عاجزی سے پکارو۔ بے شک تم ان سے زیادہ رحمت کے حقدار ہو',
    },
    {
      'arabic': '۞ إِنَّ الَّذِينَ تَوَفَّاهُمُ الْمَلَائِكَةُ ظَالِمِي أَنفُسِهِمْ قَالُوا فِيمَ كُنتُمْ قَالُوا كُنَّا مُسْتَضْعَفِينَ فِي الْأَرْضِ قَالُوا أَلَمْ تَكُن تَأْتِيكُمْ رُسُلُكُم بِالْبَيِّنَاتِ قَالُوا بَلَىٰ قَالُوا فَادْعُوا وَمَا دُعَاء الْكَافِرِينَ إِلَّا فِي ضَلَالٍ ﴿٥٠﴾',
      'translation': 'Indeed, those whom the angels take [in death] while wronging themselves [will hear them say to them], "In what [condition] were you?" They will say, "We were oppressed in the land." The angels will say, "Was not the earth of Allah spacious [enough] for you to emigrate therein?" Those are the ones whose refuge will be Hell - and what a wretched destination.',
      'reference': 'Surah An-Nisa 4:50',
      'urdu_translation': 'بے شک جنہیں فرشتے قتل کر دیں گے جب وہ اپنے آپ پر ظلم کر رہے ہوں گے [انہیں کہیں گے] "کیا حال تھا؟" وہ کہیں گے "ہم زمین میں مجبور تھے" فرشتے کہیں گے "کیا اللہ کی زمین تمہارے لیے تنگ نہیں تھی کہ اس میں ہجرت نہ کرو؟" یہی وہ لوگ ہیں جن کی جگہ جہنم ہے اور کیا برا مقام ہے',
    },
    {
      'arabic': '۞ وَلَا تَحْسَبَنَّ اللَّهَ غَافِلًا عَمَّا يَعْمَلُ الظَّالِمُونَ ۚ إِنَّمَا يُؤَخِّرُهُمْ لِيَوْمٍ تَشْخَصُ فِيهِ الْأَبْصَارُ ﴿٤٢﴾',
      'translation': 'And never think that Allah is unaware of what the wrongdoers do. He only delays them for a Day when eyes will stare [in horror].',
      'reference': 'Surah Ibrahim 14:42',
      'urdu_translation': 'اور اللہ کو یہ نہ سمجھنا کہ ظالموں کے کاموں سے غافل ہے۔ وہ تو انہیں اس دن تک ملتا ہے جب آنکھیں گھبرا کر دیکھیں گی',
    },
    {
      'arabic': '۞ وَمَن يَعْمَلْ سُوءًا أَوْ يَظْلِمْ نَفْسَهُ ثُمَّ يَسْتَغْفِرِ اللَّهَ يَجِدِ اللَّهَ غَفُورًا رَّحِيمًا ﴿١١٠﴾',
      'translation': 'And whoever does a wrong or wrongs himself but then seeks forgiveness from Allah will find Allah Forgiving and Merciful.',
      'reference': 'Surah An-Nisa 4:110',
      'urdu_translation': 'اور جو شخص برائی کرتا ہے یا اپنے آپ پر ظلم کرتا ہے پھر اللہ سے معافی مانگے گا تو وہ اللہ کو معاف کرنے والا، بڑا مہربان پائے گا',
    },
    {
      'arabic': '۞ وَلَقَدْ يَسَّرْنَا الْقُرْآنَ لِلذِّكْرِ فَهَلْ مِن مُّدَّكِرٍ ﴿٢٧﴾',
      'translation': 'And We have certainly made the Quran easy for remembrance, so is there any who will remember?',
      'reference': 'Surah Al-Qamar 54:17',
      'urdu_translation': 'اور ہم نے قرآن کو ذکر کے لیے آسان بنا دیا ہے، پھر کیا کوئی ایسا ہے جو ذکر کرے؟',
    },
    {
      'arabic': '۞ وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ ﴿٣﴾',
      'translation': 'And whoever relies upon Allah - then He is sufficient for him.',
      'reference': 'Surah At-Talaq 65:3',
      'urdu_translation': 'اور جو شخص اللہ پر بھروسہ کرتا ہے تو اللہ اس کے لیے کافی ہے',
    },
    {
      'arabic': '۞ وَلَا يَحْسَبَنَّ الَّذِينَ كَفَرُوا أَنَّمَا نُمْلِي لَهُمْ خَيْرٌ لِّأَنفُسِهِمْ ۚ إِنَّمَا نُمْلِي لَهُمْ لِيَزْدَادُوا إِثْمًا ۖ وَلَهُمْ عَذَابٌ مُّهِينٌ ﴿٥٥﴾',
      'translation': 'And let not those who disbelieve ever think that [because] We grant them respite, it is better for themselves. We only grant them respite so that they may increase in sin, and for them is a humiliating punishment.',
      'reference': 'Surah Al Imran 3:55',
      'urdu_translation': 'اور جو لوگ کفر کرتے ہیں انہیں یہ نہ سمجھنا چاہیے کہ ہم نے انہیں مہلت دی ہے تو یہ ان کے لیے بہتر ہے۔ ہم نے انہیں مہلت اس لیے دی ہے کہ وہ گناہوں میں اضافہ کریں اور ان کے لیے ذلت کا عذاب ہے',
    },
    {
      'arabic': '۞ وَلَقَدْ أَرْسَلْنَا مُوسَىٰ بِآيَاتِنَا أَنْ أَخْرِجْ قَوْمَكَ مِنَ الظُّلُمَاتِ إِلَى النُّورِ وَذَكِّرْهُم بِأَيَّامِ اللَّهِ ۚ إِنَّ فِي ذَٰلِكَ لَآيَاتٍ لِّكُلِّ صَبَّارٍ شَكُورٍ ﴿٣٠﴾',
      'translation': 'And We did certainly send Moses with Our signs, [saying], "Bring out your people from darknesses into light and remind them of the days of Allah." Indeed, in that are signs for everyone patient and grateful.',
      'reference': 'Surah Ibrahim 14:142',
      'urdu_translation': 'اور ہم نے موسیٰ کو اپنی نشانیوں کے ساتھ بھیجا کہ اپنی قوم کو تاریکیوں سے نکال کر روشنی میں لاؤ اور انہیں اللہ کے دنوں کی یاد دہانی کرو۔ بے شک اس میں ہر صابر اور شکر گزار کے لیے نشانیاں ہیں',
    },
    {
      'arabic': '۞ وَلَقَدْ نَادَانَا نُوحٌ فَلَنِعْمَ الْمُجِيبُونَ ﴿٧٦﴾',
      'translation': 'And Noah had certainly called upon Us, and excellent is the responder.',
      'reference': 'Surah Al-Anbiya 21:76',
      'urdu_translation': 'اور نوح نے ہم سے ضرور دعا کی تھی، اور ہم بہترین جواب دینے والے ہیں',
    },
    {
      'arabic': '۞ وَمَن يَشْكُرْ فَإِنَّمَا يَشْكُرُ لِنَفْسِهِ ۖ وَمَن كَفَرَ فَإِنَّ اللَّهَ غَنِيٌّ حَمِيدٌ ﴿١٨﴾',
      'translation': 'And whoever is grateful - then only is grateful for [the benefit of] himself. And whoever denies - indeed, Allah is Free of need and Praiseworthy.',
      'reference': 'Surah Luqman 31:18',
      'urdu_translation': 'اور جو شخص شکر گزار ہے تو وہ صرف اپنے لیے شکر گزار ہے، اور جو کفر کرتا ہے تو بے شک اللہ بے پروا اور تعریف کے لائق ہے',
    },
    {
      'arabic': '۞ وَلَقَدْ فَتَنَّا قَبْلَهُمْ قَوْمَ فِرْعَوْنَ وَجَاءَهُمْ رَسُولٌ كَرِيمٌ ﴿١٧﴾',
      'translation': 'And We had certainly tested before them the people of Pharaoh, and there came to them a noble messenger.',
      'reference': 'Surah Ad-Dukhan 44:17',
      'urdu_translation': 'اور ہم نے ان سے پہلے فرعون کی قوم کو ضرور آزمایا تھا، اور ان کے پاس ایک بزرگ رسول آیا تھا',
    },
    {
      'arabic': '۞ وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا ﴿٢﴾',
      'translation': 'And whoever fears Allah - He will make for him a way out.',
      'reference': 'Surah At-Talaq 65:2',
      'urdu_translation': 'اور جو شخص اللہ سے ڈرتا ہے، اللہ اس کے لیے راستہ نکال دے گا',
    },
    {
      'arabic': '۞ وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ وَكِيلٌ ﴿١٧٣﴾',
      'translation': 'And whoever relies upon Allah - then He is sufficient for him, and He is a Trustee.',
      'reference': 'Surah At-Talaq 65:173',
      'urdu_translation': 'اور جو شخص اللہ پر بھروسہ کرتا ہے تو اللہ اس کے لیے کافی اور سند ہے',
    },
    {
      'arabic': '۞ وَإِذَا مَسَّ الْإِنسَانَ ضُرٌّ دَعَا رَبَّهُ مُنِيبًا إِلَيْهِ ثُمَّ إِذَا خَوَّلَهُ نِعْمَةً مِّنْهُ نَسِيَ مَا كَانَ يَدْعُو إِلَيْهِ مِن قَبْلُ وَجَعَلَ لِلَّهِ أَندَادًا لِّيُضِلَّ عَن سَبِيلِهِ ۚ قُلْ تَمَتَّعْ بِكُفْرِكَ قَلِيلًا ۖ إِنَّكَ مِنْ أَصْحَابِ النَّارِ ﴿٦٦﴾',
      'translation': 'And when harm touches man, he calls upon his Lord, turning to Him [alone]; then when He bestows on him a favor from Himself, he forgets His [previous] supplication to Him and sets rivals equal to Allah to mislead from His way. Say, "Enjoy your disbelief briefly; indeed, you are of the companions of the Fire."',
      'reference': 'Surah Az-Zumar 39:66',
      'urdu_translation': 'اور جب انسان کو تکلیف پہنچتی ہے تو وہ اپنے رب کو پکارتا ہے اور اس کی طرف متوجہ ہوتا ہے، پھر جب اللہ اس پر اپنی طرف سے نعمت دیتا ہے تو وہ بھول جاتا ہے کہ وہ اس سے پہلے اس کی طرف کیا پکار رہا تھا اور اللہ کے ہمسر (برابر) بناتا ہے اس کے راستے سے ہٹانے کے لیے۔ کہه دو، "تھوڑی دیر کفر کا لطف اٹھاؤ۔ بے شک تم جہنم والوں میں سے ہو"',
    },
    {
      'arabic': '۞ وَلَقَدْ أَرْسَلْنَا نُوحًا إِلَىٰ قَوْمِهِ فَلَبِثَ فِيهِمْ أَلْفَ سَنَةٍ إِلَّا خَمْسِينَ عَامًا فَأَخَذَهُمُ الطُّوفَانُ وَهُمْ ظَالِمُونَ ﴿١٤﴾',
      'translation': 'And We did send Noah to his people, and he remained among them a thousand years minus fifty years, and the flood seized them while they were wrongdoers.',
      'reference': 'Surah Al-Ankabut 29:14',
      'urdu_translation': 'اور ہم نے نوح کو اس کی قوم کے پاس بھیجا، پھر اس نے ان کے درمیان ہزار سال قیام کیا مگر پچاس سال کے علاوہ، پھر طوفان نے انہیں پکڑ لیا جبکہ وہ ظالِم تھے',
    },
    {
      'arabic': '۞ وَلَقَدْ كَرَّمْنَا بَنِي آدَمَ وَحَمَلْنَاهُمْ فِي الْبَرِّ وَالْبَحْرِ وَرَزَقْنَاهُم مِّنَ الطَّيِّبَاتِ وَفَضَّلْنَاهُمْ عَلَىٰ كَثِيرٍ مِّمَّنْ خَلَقْنَا تَفْضِيلًا ﴿٧٠﴾',
      'translation': 'And We have certainly honored the children of Adam and carried them on the land and sea and provided for them of the good things and preferred them over much of what We have created, with [definite] preference.',
      'reference': 'Surah Al-Isra 17:70',
      'urdu_translation': 'اور ہم نے بے شک آدم کی اولاد کا اعزاز کیا اور انہیں برّ اور بحر میں سوار کیا اور انہیں نیک چیزوں سے روزی دی اور انہیں بہت سی مخلوقات پر ہم نے فضل کیا',
    },
  ];

  // Collection of Hadith with translations
  final List<Map<String, String>> _hadithCollection = [
    {
      'arabic': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لاَ يَؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      'translation': 'Anas ibn Malik reported: The Messenger of Allah, peace be upon him, said: "None of you believes until he wishes for his brother what he wishes for himself."',
      'reference': 'Sahih al-Bukhari 13',
      'urdu_translation': 'انس بن مالک رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "تم میں سے کوئی شخص ایمان نہیں لائے گا جب تک کہ وہ اپنے بھائی کے لیے وہی چاہے جو اپنے لیے چاہتا ہے"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Whoever takes a path upon which to seek knowledge, Allah will make easy for him a path to Paradise."',
      'reference': 'Sahih Muslim 2699',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص علم حاصل کرنے کا راستہ اختیار کرتا ہے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے"',
    },
    {
      'arabic': 'عَنْ عَبْدِ اللَّهِ بْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّمَا الْعَمَلُ بِالنِّيَّاتِ وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      'translation': 'Umar ibn Al-Khattab reported: The Messenger of Allah, peace be upon him, said: "Actions are judged by intentions, and everyone will be rewarded according to their intention."',
      'reference': 'Sahih al-Bukhari 1',
      'urdu_translation': 'عبداللہ بن عمر رضی اللہ عنہما سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "اعمال نیت کے اعتبار سے ہیں اور ہر شخص کو وہی ملے گا جو اس نے چاہا تھا"',
    },
    {
      'arabic': 'عَنْ أَبِي ذَرٍّ الْغِفَارِيِّ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ لِيَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: يَا أَبَا ذَرٍّ إِذَا رَأَيْتَ الْحَسَنَ فَاقْصُصْهُ وَإِذَا رَأَيْتَ الْمُنْكَرَ فَغَيِّرْهُ',
      'translation': 'Abu Dharr Al-Ghifari reported: The Messenger of Allah, peace be upon him, said to me: "O Abu Dharr! When you see goodness, promote it, and when you see evil, change it."',
      'reference': 'Sunan Ibn Majah 4009',
      'urdu_translation': 'ابوذر غفاری رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے مجھ سے فرمایا: "اے ابوذر! جب تم نیکی دیکھو تو اسے پھیلاؤ اور جب برائی دیکھو تو اسے بدل دو"',
    },
    {
      'arabic': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ وَمَلَائِكَتَهُ يُصَلُّونَ عَلَى النَّبِيِّ يَا أَيُّهَا الَّذِينَ آمَنُوا صَلُّوا عَلَيْهِ وَسَلِّمُوا تَسْلِيمًا',
      'translation': 'Anas ibn Malik reported: The Messenger of Allah, peace be upon him, said: "Allah and His angels send blessings on the Prophet. O you who believe, send blessings on him and greet him with peace."',
      'reference': 'Sahih al-Bukhari 3347',
      'urdu_translation': 'انس بن مالک رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "اللہ اور اس کے فرشتے نبی پر درود بھیجتے ہیں۔ اے ایمان والو! تم بھی اس پر درود بھیجو اور اسے سلام کرو"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ يُحِبُّ التَّوْبَةَ وَيُحِبُّ التَّطْهِيرَ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Indeed, Allah loves repentance and loves purification."',
      'reference': 'Sahih Muslim 2739',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "بے شک اللہ توبہ سے محبت کرتا ہے اور پاکیزگی سے محبت کرتا ہے"',
    },
    {
      'arabic': 'عَنْ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ أَحَبَّ أَنْ يُبَادَ الْمَلَأُ الْأَعْلَى فَلْيُحَدِّثْ بِالْحَدِيثِ',
      'translation': 'Aisha reported: The Messenger of Allah, peace be upon him, said: "Whoever likes that the highest group of people should visit him, let him narrate traditions (Hadith)."',
      'reference': 'Sunan Ibn Majah 131',
      'urdu_translation': 'عائشہ رضی اللہ عنہا سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص یہ پسند کرتا ہے کہ سب سے بلند درجے کے لوگ اس کے پاس آئیں، وہ حدیثیں بیان کرے"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّمَا بَعَثْتُ لِأُتَمِّمَ صَالِحَ الْأَعْمَالِ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "I was sent only to perfect good deeds."',
      'reference': 'Sunan Ibn Majah 131',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "میں صرف اس لیے بھیجا گیا تھا کہ نیک اعمال کو مکمل کروں"',
    },
    {
      'arabic': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لاَ تَحَاسَدُوا وَلاَ تَبَاغَضُوا وَلاَ تَنَافَسُوا وَكُونُوا عِبَادَ اللَّهِ إِخْوَانًا',
      'translation': 'Anas ibn Malik reported: The Messenger of Allah, peace be upon him, said: "Do not envy one another, do not hate one another, do not be angry with one another, and be servants of Allah as brothers."',
      'reference': 'Sahih Muslim 2564',
      'urdu_translation': 'انس بن مالک رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "ایک دوسرے پر حسد نہ کرو، ایک دوسرے سے نفرت نہ کرو، ایک دوسرے سے غصہ نہ کرو، اور اللہ کے بندے کے طور پر ایک دوسرے کے بھائی ہو جاؤ"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Whoever believes in Allah and the Last Day, let him speak good or remain silent."',
      'reference': 'Sahih al-Bukhari 6039',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص اللہ اور آخرت پر ایمان رکھتا ہے، وہ نیک بات کرے یا خاموش رہے"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ يُحِبُّ الْحَيَّاءَ وَيُحِبُّ الْعَفَافَ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Indeed, Allah loves modesty and chastity."',
      'reference': 'Sahih al-Bukhari 6065',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "بے شک اللہ حیاء اور عفاف سے محبت کرتا ہے"',
    },
    {
      'arabic': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لاَ يَأْكُلُ الرِّبا أَحَدٌ إِلاَّ وَلَهَ ثَلاَثَةُ أَشْيَاخٍ',
      'translation': 'Anas ibn Malik reported: The Messenger of Allah, peace be upon him, said: "No one consumes usury but has seventy demons accompany him."',
      'reference': 'Sunan Ibn Majah 2273',
      'urdu_translation': 'انس بن مالک رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "کوئی شخص سود کھاتا ہے تو اس کے ساتھ ستر شیاطین ہوتے ہیں"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Whoever takes a path upon which to seek knowledge, Allah will make easy for him a path to Paradise."',
      'reference': 'Sahih Muslim 2699',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص علم حاصل کرنے کا راستہ اختیار کرتا ہے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ يُحِبُّ الْحَيَّاءَ وَيُحِبُّ الْعَفَافَ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Indeed, Allah loves modesty and chastity."',
      'reference': 'Sahih al-Bukhari 6065',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "بے شک اللہ حیاء اور عفاف سے محبت کرتا ہے"',
    },
    {
      'arabic': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لاَ يَأْكُلُ الرِّبا أَحَدٌ إِلاَّ وَلَهَ ثَلاَثَةُ أَشْيَاخٍ',
      'translation': 'Anas ibn Malik reported: The Messenger of Allah, peace be upon him, said: "No one consumes usury but has seventy demons accompany him."',
      'reference': 'Sunan Ibn Majah 2273',
      'urdu_translation': 'انس بن مالک رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "کوئی شخص سود کھاتا ہے تو اس کے ساتھ ستر شیاطین ہوتے ہیں"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Whoever believes in Allah and the Last Day, let him speak good or remain silent."',
      'reference': 'Sahih al-Bukhari 6039',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص اللہ اور آخرت پر ایمان رکھتا ہے، وہ نیک بات کرے یا خاموش رہے"',
    },
    {
      'arabic': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      'translation': 'Abu Huraira reported: The Messenger of Allah, peace be upon him, said: "Whoever takes a path upon which to seek knowledge, Allah will make easy for him a path to Paradise."',
      'reference': 'Sahih Muslim 2699',
      'urdu_translation': 'ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا: "جو شخص علم حاصل کرنے کا راستہ اختیار کرتا ہے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے"',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _showUrdu = widget.showUrdu;
  }

  Future<void> _loadPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentVerseIndex = prefs.getInt('currentVerseIndex') ?? 0;
      _isBookmarked = prefs.getBool('isBookmarked') ?? false;
    });
  }

  Future<void> _savePreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('currentVerseIndex', _currentVerseIndex);
    await prefs.setBool('isBookmarked', _isBookmarked);
  }

  void _toggleLanguage() {
    setState(() {
      _showUrdu = !_showUrdu;
    });
  }

  void _nextVerse() {
    setState(() {
      _currentVerseIndex = (_currentVerseIndex + 1) % _quranicVerses.length;
    });
    _savePreferences();
  }

  void _previousVerse() {
    setState(() {
      _currentVerseIndex = (_currentVerseIndex - 1 + _quranicVerses.length) % _quranicVerses.length;
    });
    _savePreferences();
  }

  void _randomVerse() {
    setState(() {
      _currentVerseIndex = Random().nextInt(_quranicVerses.length);
    });
    _savePreferences();
  }

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    _savePreferences();
  }

  Widget _buildVerseCard(Map<String, String> verse) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: widget.isDarkMode ? Colors.black26 : Colors.grey.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Arabic Text
          Text(
            verse['arabic']!,
            textAlign: TextAlign.right,
            style: GoogleFonts.amiriQuran(
              fontSize: 28,
              color: widget.isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
            
          const SizedBox(height: 20),
            
          // Translation
          Text(
            _showUrdu ? verse['urdu_translation']! : verse['translation']!,
            textAlign: TextAlign.left,
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[800],
            ),
          ),
            
          const SizedBox(height: 16),
            
          // Reference
          Text(
            verse['reference']!,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
            
          const SizedBox(height: 20),
            
          // Bookmark Button
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: Icon(
                _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: _isBookmarked ? Colors.green[700] : (widget.isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              ),
              onPressed: _toggleBookmark,
              tooltip: _isBookmarked ? 'Remove Bookmark' : 'Bookmark Verse',
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final verse = _quranicVerses[_currentVerseIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Quranic Verses',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: widget.isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: widget.isDarkMode ? Colors.grey[800] : Colors.green[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.translate : Icons.language),
            onPressed: _toggleLanguage,
            tooltip: _showUrdu ? 'Show English' : 'Show Urdu',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.isDarkMode
                ? [Colors.grey[900]!, Colors.grey[800]!]
                : [Colors.green[700]!, Colors.green[50]!],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.grey[800] : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isDarkMode ? Colors.black26 : Colors.grey.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      '🕌',
                      style: TextStyle(fontSize: 40),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Spiritual Healing',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: widget.isDarkMode ? Colors.white : Colors.green[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Find peace through Quranic wisdom',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

              const SizedBox(height: 24),

              // Verse Card
              _buildVerseCard(verse).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Navigation Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _previousVerse,
                    icon: const Icon(Icons.arrow_back),
                    label: Text('Previous', style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDarkMode ? Colors.grey[700] : Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  
                  ElevatedButton.icon(
                    onPressed: _randomVerse,
                    icon: const Icon(Icons.shuffle),
                    label: Text('Random', style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDarkMode ? Colors.grey[700] : Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  
                  ElevatedButton.icon(
                    onPressed: _nextVerse,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('Next', style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDarkMode ? Colors.grey[700] : Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Hadith Section Title
              Text(
                'Prophetic Wisdom',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: widget.isDarkMode ? Colors.white : Colors.green[800],
                ),
              ),

              const SizedBox(height: 16),

              // Hadith Cards
              ..._hadithCollection.map((hadith) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? Colors.grey[800] : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: widget.isDarkMode ? Colors.black26 : Colors.grey.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Arabic Text
                      Text(
                        hadith['arabic']!,
                        textAlign: TextAlign.right,
                        style: GoogleFonts.amiri(
                          fontSize: 20,
                          color: widget.isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Translation
                      Text(
                        _showUrdu ? hadith['urdu_translation']! : hadith['translation']!,
                        textAlign: TextAlign.left,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Reference
                      Text(
                        hadith['reference']!,
                        textAlign: TextAlign.right,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
              }),
            ],
          ),
        ),
      ),
    );
  }
}
