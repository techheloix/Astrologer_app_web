/*
 * Curated Hindi for the site's UI text.
 *
 * The language dropdown is Google Translate, which machine-translates every
 * page and often produces awkward Hindi. While Hindi is selected this file
 * swaps known English UI strings for reviewed Hindi and marks them
 * translate="no" so Google leaves them alone; everything not listed here
 * still falls back to Google. English, Tamil and Telugu are never touched
 * (original text is restored as soon as another language is chosen).
 *
 * The same English string always maps to the same Hindi string, since lookup
 * is by exact (case-insensitive) text. To add/fix a phrase, edit DICT below.
 */
(function () {
    'use strict';

    var DICT = {
        // ── Header / menu ──
        'menu': 'मेनू', 'kundli': 'कुंडली', 'kundali': 'कुंडली', 'kundli matching': 'कुंडली मिलान',
        'kundali matching': 'कुंडली मिलान', 'free janam kundali': 'निःशुल्क जन्म कुंडली', 'products': 'उत्पाद',
        'horoscope': 'राशिफल', "today's panchang": 'आज का पंचांग', 'panchang': 'पंचांग', 'puja': 'पूजा',
        'reports': 'रिपोर्ट', 'shop': 'दुकान', 'blog': 'ब्लॉग', 'links': 'लिंक', 'go to blog': 'ब्लॉग पर जाएँ',
        'contact us': 'संपर्क करें', 'get advice on': 'सलाह लें', 'download our apps': 'हमारे ऐप डाउनलोड करें',
        'auto': 'स्वचालित', 'day': 'दिन', 'night': 'रात', 'chat with an astrodev': 'AstroDev से चैट करें',
        'clear notifications': 'सूचनाएँ हटाएँ', 'no notification yet': 'अभी कोई सूचना नहीं है',
        'my account': 'मेरा खाता', 'my wallet': 'मेरा वॉलेट', 'my chats': 'मेरी चैट', 'my ai chats': 'मेरी एआई चैट',
        'my calls': 'मेरी कॉल', 'my orders': 'मेरे ऑर्डर', 'my puja order': 'मेरे पूजा ऑर्डर', 'my reports': 'मेरी रिपोर्ट',
        'my following': 'मेरे फ़ॉलोइंग', 'sign out': 'साइन आउट', 'sign in': 'साइन इन',
        'accept chat request': 'चैट अनुरोध स्वीकार करें', 'start chat': 'चैट शुरू करें', 'reject chat': 'चैट अस्वीकार करें',
        'accept call request': 'कॉल अनुरोध स्वीकार करें', 'start call': 'कॉल शुरू करें', 'reject call': 'कॉल अस्वीकार करें',
        'get consultation from experts': 'विशेषज्ञों से परामर्श लें', 'first chat free': 'पहली चैट निःशुल्क',
        'enter your mobile number to continue': 'जारी रखने के लिए अपना मोबाइल नंबर दर्ज करें',
        'continue with gmail': 'जीमेल से जारी रखें', 'terms of use': 'उपयोग की शर्तें', 'privacy policy': 'गोपनीयता नीति',
        'otp verification': 'ओटीपी सत्यापन', 'edit': 'संपादित करें', 'resend otp': 'ओटीपी दोबारा भेजें',
        'download our app for better experience': 'बेहतर अनुभव के लिए हमारा ऐप डाउनलोड करें',
        'astrologer account detected': 'ज्योतिषी खाता मिला', 'go to astrologer login': 'ज्योतिषी लॉगिन पर जाएँ',
        'enter mobile number.': 'मोबाइल नंबर दर्ज करें।', 'enter otp': 'ओटीपी दर्ज करें',

        // ── Hero / home ──
        'free!': 'निःशुल्क!', 'right now.': 'अभी।', 'first session free': 'पहला सत्र निःशुल्क',
        'talk to experts instantly': 'विशेषज्ञों से तुरंत बात करें', '100% private': '100% निजी',
        'verified experts': 'सत्यापित विशेषज्ञ', 'safe payments': 'सुरक्षित भुगतान',
        'how would you like to connect?': 'आप किस तरह जुड़ना चाहेंगे?', 'instant guidance': 'तुरंत मार्गदर्शन',
        'get answers right away. no waiting, no need to wait for an astrologer to accept.': 'तुरंत जवाब पाएँ। न इंतज़ार, न ही ज्योतिषी के स्वीकार करने की प्रतीक्षा।',
        'start instantly': 'तुरंत शुरू करें', 'no waiting': 'कोई इंतज़ार नहीं', 'available anytime': 'कभी भी उपलब्ध',
        'get instant guidance': 'तुरंत मार्गदर्शन पाएँ', 'personal consultation': 'व्यक्तिगत परामर्श',
        'may require a short wait': 'थोड़ा इंतज़ार करना पड़ सकता है', 'available 24x7': '24x7 उपलब्ध',
        'astrologers online round the clock, even at 3 am': 'ज्योतिषी चौबीसों घंटे ऑनलाइन, रात के 3 बजे भी',
        'available for chat & call consultation': 'चैट और कॉल परामर्श के लिए उपलब्ध',
        'pick your sign. read your day.': 'अपनी राशि चुनें। अपना दिन जानें।',
        'twelve signs, one rotation. or click yours to lock the wheel.': 'बारह राशियाँ, एक चक्र। या अपनी राशि पर क्लिक करके चक्र रोकें।',
        'loading...': 'लोड हो रहा है...', 'loading..': 'लोड हो रहा है...', 'mood': 'मिज़ाज', 'active': 'सक्रिय', 'love': 'प्रेम',
        'career': 'करियर', 'money': 'धन', 'lucky number:': 'शुभ अंक:', 'lucky color:': 'शुभ रंग:', 'lucky number': 'शुभ अंक',
        'lucky color': 'शुभ रंग', 'red': 'लाल', 'read full forecast': 'पूरा राशिफल पढ़ें', 'live now': 'अभी लाइव',
        'celebrity': 'सेलिब्रिटी', 'languages': 'भाषाएँ', 'experience': 'अनुभव', '/min': '/मिनट', '/min.': '/मिनट',
        'chat': 'चैट', 'more astrologers →': 'और ज्योतिषी →', 'available instantly, 24x7': 'तुरंत उपलब्ध, 24x7',
        'chat with ai astrologers': 'एआई ज्योतिषियों से चैट करें', 'more ai astrologers →': 'और एआई ज्योतिषी →',
        'everything astrology, in one app': 'ज्योतिष से जुड़ी हर सुविधा, एक ही ऐप में',
        'six ways to get life answers.': 'जीवन के सवालों के जवाब पाने के छह तरीके।', 'daily horoscope': 'दैनिक राशिफल',
        'your personalised daily star forecast.': 'आपके लिए तैयार किया गया दैनिक राशिफल।', 'today panchang': 'आज का पंचांग',
        'auspicious timings, tithi & nakshatra.': 'शुभ मुहूर्त, तिथि और नक्षत्र।', 'free kundli': 'निःशुल्क कुंडली',
        'generate your birth chart in 30s.': '30 सेकंड में अपनी जन्म कुंडली बनाएँ।', 'kundli match': 'कुंडली मिलान',
        'compatibility scan, 36 gunas.': 'अनुकूलता की जाँच, 36 गुण।', 'compatibility': 'अनुकूलता',
        'check your zodiac compatibility.': 'अपनी राशि की अनुकूलता जाँचें।', 'from the journal': 'हमारे ब्लॉग से',
        'read between the stars.': 'सितारों के बीच की बातें पढ़ें।', 'all blogs →': 'सभी ब्लॉग →', 'what people say': 'लोग क्या कहते हैं',
        'stories from the other side of the chat.': 'चैट के दूसरी ओर की कहानियाँ।', 'total customers': 'कुल ग्राहक',
        'total astrologers': 'कुल ज्योतिषी', 'average rating': 'औसत रेटिंग', 'chat/call minutes': 'चैट/कॉल मिनट',
        'press & media': 'प्रेस और मीडिया', 'from your question to the guidance you need.': 'आपके सवाल से लेकर ज़रूरी मार्गदर्शन तक।',
        'tell us about you.': 'हमें अपने बारे में बताएँ।', 'choose how you want to connect.': 'चुनें कि आप कैसे जुड़ना चाहते हैं।',
        'start your conversation.': 'अपनी बातचीत शुरू करें।', 'get guidance for what matters.': 'जो ज़रूरी है, उसके लिए मार्गदर्शन पाएँ।',
        '13 languages · 40+ specialties': '13 भाषाएँ · 40+ विशेषज्ञताएँ', 'coming soon': 'जल्द आ रहा है', 'customers': 'ग्राहक',
        'astrology reveals the will of god.': 'ज्योतिष ईश्वर की इच्छा को प्रकट करता है।',
        'how an online consultation works.': 'ऑनलाइन परामर्श कैसे काम करता है।', 'twelve signs · one sky': 'बारह राशियाँ · एक आकाश',
        'conclusion': 'निष्कर्ष', 'begin a free chat →': 'निःशुल्क चैट शुरू करें →', 'frequently asked': 'अक्सर पूछे जाने वाले',
        'questions, before you ask one.': 'आपके पूछने से पहले ही जवाब।', 'why is astrology so accurate?': 'ज्योतिष इतना सटीक क्यों है?',
        'is astrology prediction true?': 'क्या ज्योतिषीय भविष्यवाणी सच होती है?',
        'how can online astrology help me in predicting the future?': 'ऑनलाइन ज्योतिष भविष्य जानने में मेरी कैसे मदद कर सकता है?',
        'live sessions': 'लाइव सत्र', 'live': 'लाइव', 'view more': 'और देखें', 'stories': 'कहानियाँ', 'previous': 'पिछला',
        'next': 'अगला', 'about us': 'हमारे बारे में', 'sponsored': 'प्रायोजित', 'emergency': 'आपातकालीन', 'secure': 'सुरक्षित',
        'free': 'निःशुल्क', 'load more': 'और लोड करें', 'online': 'ऑनलाइन', 'offline': 'ऑफ़लाइन', 'follow': 'फ़ॉलो करें',
        'unfollow': 'अनफ़ॉलो करें', 'unblock': 'अनब्लॉक करें', 'report and block': 'रिपोर्ट करें और ब्लॉक करें',
        'explore more': 'और जानें', 'ours blogs': 'हमारे ब्लॉग', 'read more': 'और पढ़ें', 'no blog available': 'कोई ब्लॉग उपलब्ध नहीं है',
        'recent blogs': 'हाल के ब्लॉग', 'our astrologers': 'हमारे ज्योतिषी', 'astrology videos': 'ज्योतिष वीडियो',
        'home': 'होम', 'admin': 'एडमिन',

        // ── Forms / labels ──
        'birth details': 'जन्म विवरण', 'close': 'बंद करें', 'name': 'नाम', 'contact no*': 'संपर्क नंबर*', 'gender': 'लिंग',
        'male': 'पुरुष', 'female': 'महिला', 'other': 'अन्य', 'birthdate': 'जन्म तिथि', 'birthtime': 'जन्म समय',
        'birthplace': 'जन्म स्थान', 'marital status': 'वैवाहिक स्थिति', 'single': 'अविवाहित', 'married': 'विवाहित',
        'divorced': 'तलाकशुदा', 'occupation': 'व्यवसाय', 'topic of concern': 'चिंता का विषय', 'topic of concern *': 'चिंता का विषय *',
        'select time you want to call': 'कॉल का समय चुनें', 'select time you want to chat': 'चैट का समय चुनें',
        '5 mins': '5 मिनट', '10 mins': '10 मिनट', '15 mins': '15 मिनट', '20 mins': '20 मिनट', '25 mins': '25 मिनट',
        '30 mins': '30 मिनट', '3 mins': '3 मिनट', '1 hour': '1 घंटा', '2 hour': '2 घंटे', 'call mode': 'कॉल का तरीका',
        'instant call': 'तुरंत कॉल', 'schedule appointment': 'अपॉइंटमेंट तय करें', 'schedule date': 'तारीख तय करें',
        'schedule time': 'समय तय करें', 'sort filter': 'क्रमबद्ध करें', 'low experience': 'कम अनुभव', 'high experience': 'अधिक अनुभव',
        'lowest price': 'सबसे कम कीमत', 'highest price': 'सबसे अधिक कीमत', 'all': 'सभी', 'clear': 'साफ़ करें',
        'enter name': 'नाम दर्ज करें', 'enter birthdate': 'जन्म तिथि दर्ज करें', 'enter birthtime': 'जन्म समय दर्ज करें',
        'enter birthplace': 'जन्म स्थान दर्ज करें', 'enter occupation': 'व्यवसाय दर्ज करें',
        'enter topic of concern': 'चिंता का विषय दर्ज करें',
        'name should contain only letters and be between 2 and 50 characters long.': 'नाम में केवल अक्षर होने चाहिए और उसकी लंबाई 2 से 50 अक्षरों के बीच होनी चाहिए।',
        'name should contain only letters and be between 2 and 30 characters long.': 'नाम में केवल अक्षर होने चाहिए और उसकी लंबाई 2 से 30 अक्षरों के बीच होनी चाहिए।',
        'are you connect with any astrologers?': 'क्या आप किसी ज्योतिषी से जुड़े हुए हैं?', 'reason': 'कारण',
        'submit': 'जमा करें', 'enter your reason': 'अपना कारण दर्ज करें', 'reviews :': 'समीक्षाएँ :', 'exp :': 'अनुभव :',
        'audio call': 'ऑडियो कॉल', 'specialization': 'विशेषज्ञता', 'about my services': 'मेरी सेवाओं के बारे में',
        'send gift to expert': 'विशेषज्ञ को उपहार भेजें', 'send': 'भेजें', 'how does it work?': 'यह कैसे काम करता है?',
        'these gifts are non-refundable.': 'ये उपहार वापस नहीं किए जा सकते।', 'check online availability': 'ऑनलाइन उपलब्धता देखें',
        'reviews': 'समीक्षाएँ', 'review': 'समीक्षा', 'no review found': 'कोई समीक्षा नहीं मिली',
        'get detailed report': 'विस्तृत रिपोर्ट पाएँ', 'report intake form': 'रिपोर्ट आवेदन फ़ॉर्म', 'report type': 'रिपोर्ट का प्रकार',
        'first name': 'पहला नाम', 'last name': 'उपनाम', "don't know birth time.": 'जन्म समय पता नहीं है।',
        'i want answer in': 'मुझे उत्तर चाहिए', 'hindi': 'हिन्दी', 'any comments': 'कोई टिप्पणी',
        'get report': 'रिपोर्ट पाएँ', 'enter first name': 'पहला नाम दर्ज करें', 'enter last name': 'उपनाम दर्ज करें',
        'email': 'ईमेल', 'email address': 'ईमेल पता', 'mobile': 'मोबाइल', 'phone': 'फ़ोन', 'phone no': 'फ़ोन नंबर',
        'address': 'पता', 'country': 'देश', 'state': 'राज्य', 'city': 'शहर', '--select--': '--चुनें--',
        'select country': 'देश चुनें', 'select state': 'राज्य चुनें', 'select city': 'शहर चुनें', 'select type': 'प्रकार चुनें',
        'have any questions?': 'कोई सवाल है?', 'write your message here': 'अपना संदेश यहाँ लिखें',
        'birth date': 'जन्म तिथि', 'birth time': 'जन्म समय', 'place of birth': 'जन्म स्थान', 'current address': 'वर्तमान पता',
        'pin code': 'पिन कोड', 'update profile': 'प्रोफ़ाइल अपडेट करें', 'profile': 'प्रोफ़ाइल', 'share link': 'लिंक साझा करें',
        'enter email': 'ईमेल दर्ज करें', 'phone number should contain only numbers.': 'फ़ोन नंबर में केवल अंक होने चाहिए।',
        'enter place of birth': 'जन्म स्थान दर्ज करें', 'enter current address': 'वर्तमान पता दर्ज करें',
        'enter current city': 'वर्तमान शहर दर्ज करें', 'enter pin code': 'पिन कोड दर्ज करें', 'enter city': 'शहर दर्ज करें',
        'enter flat': 'फ़्लैट नंबर दर्ज करें', 'enter locality': 'इलाका दर्ज करें', 'enter landmark': 'लैंडमार्क दर्ज करें',
        'enter pincode': 'पिनकोड दर्ज करें', 'pincode should be a 6 digit number.': 'पिनकोड 6 अंकों की संख्या होना चाहिए।',
        "please provide a birth time or select 'don't know birth time'.": "कृपया जन्म समय दें या 'जन्म समय पता नहीं है' चुनें।",

        // ── Chat / call ──
        'start the call': 'कॉल शुरू करें', 'are you sure you want to end the current session?': 'क्या आप वाकई मौजूदा सत्र समाप्त करना चाहते हैं?',
        'your call will be connected in': 'आपकी कॉल जुड़ने में', 'hrs': 'घंटे', 'min': 'मिनट', 'sec': 'सेकंड', 'cancel': 'रद्द करें',
        'send a gift': 'उपहार भेजें', 'recharge': 'रिचार्ज', 'say hi...!': 'नमस्ते कहें...!', 'join now': 'अभी जुड़ें',
        'interactive live sessions': 'इंटरैक्टिव लाइव सत्र', 'waitlist': 'प्रतीक्षा सूची', 'in this room': 'इस रूम में',
        'others are waiting': 'अन्य लोग प्रतीक्षा में हैं', 'connect now': 'अभी जुड़ें', 'exit waitlist': 'प्रतीक्षा सूची से बाहर निकलें',
        'wait time -': 'प्रतीक्षा समय -', 'to access more feautures download our app': 'अधिक सुविधाओं के लिए हमारा ऐप डाउनलोड करें',
        'is available now for a session.': 'अब सत्र के लिए उपलब्ध हैं।', 'chat': 'चैट', 'call now': 'अभी कॉल करें',
        'call': 'कॉल', 'join puja': 'पूजा में जुड़ें', 'end puja': 'पूजा समाप्त करें', 'intake form': 'आवेदन फ़ॉर्म',
        'continue call': 'कॉल जारी रखें', 'add topup': 'टॉप-अप जोड़ें', 'leave': 'छोड़ें',
        'note : call can be end after 1 min': 'नोट : कॉल 1 मिनट बाद समाप्त की जा सकती है',
        'astrologer': 'ज्योतिषी', 'update top up': 'टॉप-अप अपडेट करें',
        'your current session will expire soon. please top up now.': 'आपका मौजूदा सत्र जल्द समाप्त होने वाला है। कृपया अभी टॉप-अप करें।',
        'your current session will be expire soon. please top up now.': 'आपका मौजूदा सत्र जल्द समाप्त होने वाला है। कृपया अभी टॉप-अप करें।',
        'top up now': 'अभी टॉप-अप करें', 'rating:': 'रेटिंग:', 'description:': 'विवरण:', 'enter your review': 'अपनी समीक्षा लिखें',
        'continue chat': 'चैट जारी रखें', 'remaining :': 'शेष :', 'end': 'समाप्त करें', 'confirmation': 'पुष्टि',
        'are you sure you want to leave? your chat will be ended.': 'क्या आप वाकई छोड़ना चाहते हैं? आपकी चैट समाप्त हो जाएगी।',
        'yes': 'हाँ', 'astrologer thinking': 'ज्योतिषी विचार कर रहे हैं', 'enter your message..': 'अपना संदेश लिखें..',

        // ── Account / history / wallet ──
        'check your complete call history here.': 'अपनी पूरी कॉल हिस्ट्री यहाँ देखें।', 'ai chat history': 'एआई चैट हिस्ट्री',
        'transaction details': 'लेन-देन विवरण', 'deduction': 'कटौती', 'completed': 'पूर्ण', '📅 my appointments': '📅 मेरे अपॉइंटमेंट',
        'scheduled': 'निर्धारित', 'pending': 'लंबित', 'rejected': 'अस्वीकृत', 'expired': 'समाप्त', 'call type': 'कॉल का प्रकार',
        'amount': 'राशि', 'status': 'स्थिति', 'action': 'कार्रवाई', 'delete': 'हटाएँ', 'no appointments found.': 'कोई अपॉइंटमेंट नहीं मिला।',
        'confirm action': 'कार्रवाई की पुष्टि करें', 'are you sure you want to perform this action?': 'क्या आप वाकई यह कार्रवाई करना चाहते हैं?',
        'no, keep it': 'नहीं, रहने दें', 'yes, proceed': 'हाँ, आगे बढ़ें', 'my puja list': 'मेरी पूजा सूची', 'my puja': 'मेरी पूजा',
        'check your puja list here..': 'अपनी पूजा सूची यहाँ देखें।', 'puja name': 'पूजा का नाम', 'price': 'कीमत',
        'puja start date': 'पूजा आरंभ की तारीख', 'puja duration': 'पूजा की अवधि', 'no puja found !': 'कोई पूजा नहीं मिली!',
        'package details': 'पैकेज विवरण', 'call history': 'कॉल हिस्ट्री', 'check your complete chat history here.': 'अपनी पूरी चैट हिस्ट्री यहाँ देखें।',
        'chat history': 'चैट हिस्ट्री', 'view': 'देखें', 'my followings': 'मेरे फ़ॉलोइंग', 'check your orders history here.': 'अपने ऑर्डर का इतिहास यहाँ देखें।',
        'orders history': 'ऑर्डर का इतिहास', 'invoice': 'इनवॉइस', 'product name': 'उत्पाद का नाम', 'image': 'चित्र', 'date': 'तारीख',
        'puja broadcast link': 'पूजा प्रसारण लिंक', 'puja date': 'पूजा की तारीख', 'get refund': 'रिफ़ंड पाएँ', 'refunded': 'रिफ़ंड हो गया',
        'check your complete report history here.': 'अपनी पूरी रिपोर्ट हिस्ट्री यहाँ देखें।', 'report history': 'रिपोर्ट हिस्ट्री',
        'view report': 'रिपोर्ट देखें', 'check your balance, add money and see your complete transaction history here.': 'अपना बैलेंस देखें, पैसे जोड़ें और पूरा लेन-देन इतिहास यहाँ देखें।',
        'current balance': 'वर्तमान बैलेंस', 'add money': 'पैसे जोड़ें', 'payment logs': 'भुगतान लॉग', 'wallet transaction': 'वॉलेट लेन-देन',
        'order id': 'ऑर्डर आईडी', 'payment mode': 'भुगतान का तरीका', 'cashback amount': 'कैशबैक राशि', 'transaction history': 'लेन-देन इतिहास',
        'add money to your wallet': 'अपने वॉलेट में पैसे जोड़ें', 'available balance :': 'उपलब्ध बैलेंस :',
        'other recharge plans available for you.': 'आपके लिए अन्य रिचार्ज प्लान उपलब्ध हैं।', 'your order': 'आपका ऑर्डर',
        '% discount': '% छूट', 'and': 'और', 'your details are secure with 3rd party payment': 'आपका विवरण थर्ड-पार्टी भुगतान में सुरक्षित है',
        'refund policy': 'रिफ़ंड नीति', 'terms and condition': 'नियम और शर्तें',

        // ── Shop / puja ──
        'checkout': 'चेकआउट', 'shipping details': 'डिलीवरी विवरण', 'add address': 'पता जोड़ें', 'checkout form': 'चेकआउट फ़ॉर्म',
        'select address': 'पता चुनें', 'product detail': 'उत्पाद विवरण', 'price:': 'कीमत:', 'total price:': 'कुल कीमत:',
        'pay & order now': 'भुगतान करें और अभी ऑर्डर करें', 'buy now': 'अभी खरीदें', 'product details': 'उत्पाद विवरण',
        'recent products': 'हाल के उत्पाद', 'no products found.': 'कोई उत्पाद नहीं मिला।', 'astrologer products': 'ज्योतिषी के उत्पाद',
        'select category': 'श्रेणी चुनें', 'puja has been finished !': 'पूजा समाप्त हो चुकी है!', 'no puja category found !': 'कोई पूजा श्रेणी नहीं मिली!',
        'explore pujas': 'पूजाएँ देखें', 'puja checkout': 'पूजा चेकआउट', 'form': 'फ़ॉर्म',
        'no shipping addresses found. please add one.': 'कोई डिलीवरी पता नहीं मिला। कृपया एक पता जोड़ें।', 'puja detail': 'पूजा विवरण',
        'package:': 'पैकेज:', 'puja starts in:': 'पूजा शुरू होने में:', 'puja is ongoing': 'पूजा जारी है', 'select puja package': 'पूजा पैकेज चुनें',
        'about puja': 'पूजा के बारे में', 'benefits': 'लाभ', 'process': 'प्रक्रिया', 'packages': 'पैकेज', 'faqs': 'अक्सर पूछे जाने वाले प्रश्न',
        'puja benefits': 'पूजा के लाभ', 'puja process': 'पूजा की प्रक्रिया', 'select puja': 'पूजा चुनें',
        'choose from the puja packages listed below.': 'नीचे दिए गए पूजा पैकेजों में से चुनें।', 'add offerings': 'चढ़ावा जोड़ें',
        'enhance your experience with optional offerings like deep daan or anna daan.': 'दीप दान या अन्न दान जैसे वैकल्पिक चढ़ावे से अपने अनुभव को और बेहतर बनाएँ।',
        'sankalp details': 'संकल्प विवरण', 'provide name and gotra for sankalp.': 'संकल्प के लिए नाम और गोत्र बताएँ।',
        'participate now': 'अभी भाग लें', 'participate': 'भाग लें',

        // ── Horoscope / Kundli / Panchang ──
        'weekly': 'साप्ताहिक', 'daily': 'दैनिक', 'yearly': 'वार्षिक', "today's forecast": 'आज का राशिफल',
        'daily ratings & energy': 'दैनिक रेटिंग और ऊर्जा', 'no daily horoscope found': 'कोई दैनिक राशिफल नहीं मिला',
        'weekly horoscope': 'साप्ताहिक राशिफल', 'weekly forecast': 'साप्ताहिक पूर्वानुमान', 'weekly ratings & energy': 'साप्ताहिक रेटिंग और ऊर्जा',
        'no weekly horoscope found': 'कोई साप्ताहिक राशिफल नहीं मिला', "year's general forecast": 'वर्ष का सामान्य पूर्वानुमान',
        'annual life remarks': 'वार्षिक जीवन टिप्पणियाँ', 'no yearly horoscope found': 'कोई वार्षिक राशिफल नहीं मिला',
        'why should you check your horoscope daily?': 'आपको रोज़ अपना राशिफल क्यों देखना चाहिए?',
        // "WILL YOU BE <RICH> AND <SUCCESSFUL> IN FUTURE?" arrives as separate fragments; together they read:
        // क्या आप भविष्य में धनवान और सफल बनेंगे?
        'will you be': 'क्या आप भविष्य में', 'rich': 'धनवान', 'successful': 'सफल', 'in future?': 'बनेंगे?',
        // "ARE YOU <GETTING MARRIED> TO THE RIGHT PERSON?" -> क्या आप सही व्यक्ति से विवाह कर रहे हैं?
        'are you': 'क्या आप', 'getting married': 'सही व्यक्ति से', 'to the right person?': 'विवाह कर रहे हैं?',
        // "The <Five Elements> of Panchang" -> पंचांग के पाँच अंग
        'the': 'पंचांग के', 'five elements': 'पाँच अंग', 'of panchang': '​',
        'know what’s written in your stars!': 'जानिए आपके सितारों में क्या लिखा है!',
        'free horoscope': 'निःशुल्क राशिफल', 'no kundali match found': 'कोई कुंडली मिलान नहीं मिला',
        'free kundali matching report': 'निःशुल्क कुंडली मिलान रिपोर्ट', 'basic details for boy': 'वर के मूल विवरण',
        'basic details for girl': 'वधू के मूल विवरण', 'guna': 'गुण', 'boy': 'वर', 'girl': 'वधू', 'max points': 'अधिकतम अंक',
        'matched points': 'मिले हुए अंक', 'area of interest': 'रुचि का क्षेत्र', 'varna': 'वर्ण', 'vasya': 'वश्य', 'tara': 'तारा',
        'yoni': 'योनि', 'maitri': 'मैत्री', 'gana': 'गण', 'nature': 'प्रकृति', 'bhakuta': 'भकूट', 'nadi': 'नाड़ी',
        'boy manglik report': 'वर की मांगलिक रिपोर्ट', 'girl manglik report': 'वधू की मांगलिक रिपोर्ट',
        'kundali match points': 'कुंडली मिलान अंक', 'click to see details': 'विवरण देखने के लिए क्लिक करें', 'enter details': 'विवरण दर्ज करें',
        'north': 'उत्तर भारतीय', 'south': 'दक्षिण भारतीय', 'login to view': 'देखने के लिए लॉगिन करें',
        'kundali matching analysis': 'कुंडली मिलान विश्लेषण', 'get answers to all your questions right here.': 'अपने सभी सवालों के जवाब यहीं पाएँ।',
        'basic details': 'मूल विवरण', 'planetary position': 'ग्रह स्थिति', 'predictions': 'भविष्यवाणियाँ', 'shodashvarga': 'षोडशवर्ग',
        'ashtakvarga': 'अष्टकवर्ग', 'mahadasha': 'महादशा', 'yogini dasha': 'योगिनी दशा', 'dosha': 'दोष', 'report': 'रिपोर्ट',
        'pdf': 'पीडीएफ़', 'panchang details': 'पंचांग विवरण', 'planet': 'ग्रह', 'rashi': 'राशि', 'local degree': 'स्थानीय अंश',
        'global degree': 'वैश्विक अंश', 'nakshatra': 'नक्षत्र', 'pada': 'पद', 'horoscope chart': 'कुंडली चार्ट', 'total': 'कुल',
        'start date': 'आरंभ तिथि', 'end date': 'समाप्ति तिथि', 'mahadasha predictions': 'महादशा भविष्यवाणियाँ', 'prediction:': 'भविष्यवाणी:',
        'dasha': 'दशा', 'dasha lord': 'दशा स्वामी', 'doshas': 'दोष', 'mangal dosh': 'मंगल दोष', 'kaal sarp dosh': 'काल सर्प दोष',
        'remedies': 'उपाय', 'manglik dosh': 'मांगलिक दोष', 'pitra dosh': 'पितृ दोष', 'rahu': 'राहु', 'sun': 'सूर्य', 'saturn': 'शनि',
        'mars': 'मंगल', 'ascendant report': 'लग्न रिपोर्ट', 'details': 'विवरण', 'ascendant': 'लग्न', 'ascendant lord': 'लग्न स्वामी',
        'general prediction': 'सामान्य भविष्यवाणी', 'personalized prediction': 'व्यक्तिगत भविष्यवाणी', 'symbol': 'चिह्न',
        'lucky gem': 'शुभ रत्न', 'day for fasting': 'व्रत का दिन', 'gayatri mantra': 'गायत्री मंत्र', 'good qualities': 'अच्छे गुण',
        'bad qualities': 'कमज़ोर पक्ष', 'planet report': 'ग्रह रिपोर्ट', 'janam kundali': 'जन्म कुंडली', 'show kundali': 'कुंडली देखें',
        'saved reports': 'सहेजी गई रिपोर्ट', 'login to see your saved kundali!': 'अपनी सहेजी हुई कुंडली देखने के लिए लॉगिन करें!',
        'create online janam kundali': 'ऑनलाइन जन्म कुंडली बनाएँ', 'frequently asked questions': 'अक्सर पूछे जाने वाले प्रश्न',
        'tamil': 'तमिल', 'telgu': 'तेलुगु', 'kannada': 'कन्नड़', 'bengali': 'बंगाली', 'malayalam': 'मलयालम',
        'why should you get your janam kundali?': 'आपको अपनी जन्म कुंडली क्यों बनवानी चाहिए?',
        'make better professional decisions and career choices.': 'पेशेवर और करियर संबंधी बेहतर फ़ैसले लें।',
        'gain better clarity about your personality, strengths and weaknesses.': 'अपने व्यक्तित्व, खूबियों और कमज़ोरियों के बारे में बेहतर समझ पाएँ।',
        'know the favorable and unfavorable time periods of your life.': 'अपने जीवन के अनुकूल और प्रतिकूल समय को जानें।',
        'choose the right partner for marriage with kundali matching.': 'कुंडली मिलान से विवाह के लिए सही जीवनसाथी चुनें।',
        'tithi': 'तिथि', 'today': 'आज', 'tomorrow': 'कल', 'pick a date': 'तारीख चुनें', 'pancha angas': 'पंच अंग', 'yoga': 'योग',
        'karana': 'करण', 'celestial timings': 'खगोलीय समय', 'sunrise': 'सूर्योदय', 'sunset': 'सूर्यास्त', 'moonrise': 'चंद्रोदय',
        'moonset': 'चंद्रास्त', 'day duration': 'दिन की अवधि', 'next full moon': 'अगली पूर्णिमा', 'next new moon': 'अगली अमावस्या',
        'hindu calendar details': 'हिंदू पंचांग विवरण', 'amanta month': 'अमांत मास', 'purnimanta': 'पूर्णिमांत', 'paksha': 'पक्ष',
        'ayana': 'अयन', 'vikram samvat': 'विक्रम संवत', 'shaka samvat': 'शक संवत', 'kali samvat': 'कलि संवत', 'disha shool': 'दिशा शूल',
        'yogini nivas': 'योगिनी निवास', 'ahargana': 'अहर्गण', 'auspicious timings': 'शुभ मुहूर्त', 'brahma muhurta': 'ब्रह्म मुहूर्त',
        'abhijit muhurta': 'अभिजीत मुहूर्त', 'amrit kalam': 'अमृत काल', 'godhuli muhurta': 'गोधूलि मुहूर्त', 'vijay muhurta': 'विजय मुहूर्त',
        'nishita muhurta': 'निशीथ मुहूर्त', 'no auspicious timings data available.': 'शुभ मुहूर्त की जानकारी उपलब्ध नहीं है।',
        'inauspicious periods': 'अशुभ समय', '⚠ rahu kaal': '⚠ राहु काल', '⚠ gulika kaal': '⚠ गुलिक काल',
        '⚠ yamaganda / yamakanta': '⚠ यमगंड', '⚠ dur muhurtam': '⚠ दुर्मुहूर्त',
        'no inauspicious periods data available.': 'अशुभ समय की जानकारी उपलब्ध नहीं है।', 'festivals & vrats today': 'आज के त्योहार और व्रत',
        '☀ day choghadiya': '☀ दिन के चौघड़िया', '🌙 night choghadiya': '🌙 रात के चौघड़िया', 'astro-guide': 'ज्योतिष गाइड',
        'planetary positions': 'ग्रहों की स्थिति', 'sun sign': 'सूर्य राशि', 'moon sign': 'चंद्र राशि', 'lunar month': 'चंद्र मास',
        'lunar day': 'चंद्र तिथि', 'moon': 'चंद्रमा', 'what is panchang?': 'पंचांग क्या है?', 'the five elements of panchang are': 'पंचांग के पाँच अंग हैं',
        'vaara': 'वार', 'no panchang data available': 'पंचांग की जानकारी उपलब्ध नहीं है',
        'please try a different date or check back later.': 'कृपया कोई दूसरी तारीख चुनें या बाद में दोबारा देखें।',
        "view today's panchang": 'आज का पंचांग देखें', 'detect location': 'स्थान पता करें',

        // ── Home promo / chapters / kundli FAQ ──
        'india’s #1 astrology app.': 'भारत का नंबर 1 ज्योतिष ऐप।', 'always with you.': 'हमेशा आपके साथ।',
        'chapter 01 · the why': 'अध्याय 01 · क्यों', 'chapter 02 · the how': 'अध्याय 02 · कैसे',
        'chapter 03 · the shift': 'अध्याय 03 · बदलाव', 'chapter 04 · the daily': 'अध्याय 04 · रोज़ाना',
        'in closing': 'अंत में', 'step 1:': 'चरण 1:', 'step 2:': 'चरण 2:', 'step 3:': 'चरण 3:', 'step 4:': 'चरण 4:',
        'step 5:': 'चरण 5:', 'step 6:': 'चरण 6:', 'no kundali found': 'कोई कुंडली नहीं मिली', 'how it works :': 'यह कैसे काम करता है :',
        'video description': 'वीडियो विवरण', 'room': 'रूम', 'life': 'जीवन', 'today’s': 'आज का',
        'unlock the secrets of your destiny with our free kundli service today!.': 'हमारी निःशुल्क कुंडली सेवा से आज ही अपने भाग्य के रहस्य जानें!',
        'why is creating a kundli important for me?': 'मेरे लिए कुंडली बनवाना क्यों महत्वपूर्ण है?',
        'can an online kundli truly reflect who i am?': 'क्या ऑनलाइन कुंडली सच में मेरे व्यक्तित्व को दर्शा सकती है?',
        'do i need to know astrology to understand my kundli?': 'क्या अपनी कुंडली समझने के लिए मुझे ज्योतिष आना ज़रूरी है?',
        'what specific benefits will i gain from creating my kundli?': 'कुंडली बनवाने से मुझे कौन-कौन से लाभ मिलेंगे?',
        'is creating a kundli online really free, and are there any hidden costs?': 'क्या ऑनलाइन कुंडली बनाना सच में निःशुल्क है, और क्या कोई छिपा शुल्क है?',
        'how can i create a kundli online that resonates with my personal details?': 'मैं अपने विवरण के अनुसार ऑनलाइन कुंडली कैसे बना सकता/सकती हूँ?',
        'know how to make better financial choices and attract prosperity in life,': 'आर्थिक मामलों में बेहतर फ़ैसले लेना और जीवन में समृद्धि पाना सीखें,',
        'rasi': 'राशि', 'dina': 'दिन', 'mahendra': 'महेन्द्र', 'sthree': 'स्त्री दीर्घ', 'rajju': 'रज्जु', 'vedha': 'वेध',
        'papa score': 'पाप अंक', 'aspect': 'दृष्टि', 'affliction': 'पीड़ा', 'english': 'English'
    };

    // Phrases that embed a changing word (e.g. "Chat with Astrologer").
    var NOUN = { 'astrologer': 'ज्योतिषी', 'astrologers': 'ज्योतिषियों', 'astrodev': 'AstroDev', 'astro guru': 'AstroDev Guru' };
    function noun(s) { var k = s.trim().toLowerCase(); return NOUN[k] || null; }
    var PATTERNS = [
        [/^chat with (.+)$/i, function (m) { var n = noun(m[1]); return n && n + ' से चैट करें'; }],
        [/^call with (.+)$/i, function (m) { var n = noun(m[1]); return n && n + ' से बात करें'; }],
        // "Talk to Astrologers" -> plural already; singular needs the oblique plural
        [/^talk to (.+)$/i, function (m) { var n = noun(m[1]); return n && (n === 'ज्योतिषी' ? 'ज्योतिषियों' : n) + ' से बात करें'; }],
        [/^first session with (.+) is$/i, function (m) { var n = noun(m[1]); return n && n + ' के साथ पहला सत्र'; }]
    ];

    var SKIP = { SCRIPT: 1, STYLE: 1, TEXTAREA: 1, NOSCRIPT: 1, CODE: 1, PRE: 1 };
    var WRAP_CLASS = 'hi-ovr';
    var applied = false;

    function lookup(raw) {
        var lead = raw.match(/^\s*/)[0], trail = raw.match(/\s*$/)[0];
        var core = raw.trim().replace(/\s+/g, ' ');
        if (!core) { return null; }
        var hi = DICT[core.toLowerCase()];
        if (hi === undefined) {
            for (var i = 0; i < PATTERNS.length; i++) {
                var m = core.match(PATTERNS[i][0]);
                if (m) { hi = PATTERNS[i][1](m); if (hi) { break; } }
            }
        }
        return typeof hi === 'string' ? lead + hi + trail : null;
    }

    function isHindiSelected(ev) {
        if (ev && ev.target && ev.target.classList && ev.target.classList.contains('goog-te-combo')) {
            return ev.target.value === 'hi';
        }
        var combo = document.querySelector('.goog-te-combo');
        if (combo && combo.value) { return combo.value === 'hi'; }
        var m = document.cookie.match(/(?:^|;\s*)googtrans=\/[^\/]*\/([^;]+)/);
        return !!m && decodeURIComponent(m[1]) === 'hi';
    }

    function skipNode(node) {
        for (var p = node.parentNode; p && p.nodeType === 1; p = p.parentNode) {
            if (SKIP[p.tagName] || p.classList.contains('notranslate') || p.getAttribute('translate') === 'no') { return true; }
        }
        return false;
    }

    function applyTo(root) {
        var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
        var nodes = [], n;
        while ((n = walker.nextNode())) { nodes.push(n); }
        nodes.forEach(function (t) {
            if (!t.parentNode || skipNode(t)) { return; }
            var hi = lookup(t.nodeValue);
            if (!hi) { return; }
            var span = document.createElement('span');
            span.className = 'notranslate ' + WRAP_CLASS;
            span.setAttribute('translate', 'no');
            span.setAttribute('data-en', t.nodeValue);
            span.textContent = hi;
            t.parentNode.replaceChild(span, t);
        });
        Array.prototype.forEach.call(root.querySelectorAll('[placeholder],[title],input[type=button],input[type=submit]'), function (el) {
            ['placeholder', 'title', 'value'].forEach(function (attr) {
                if (attr === 'value' && !/^(button|submit)$/i.test(el.type || '')) { return; }
                var v = el.getAttribute(attr), bk = 'data-hi-en-' + attr;
                if (!v || el.hasAttribute(bk)) { return; }
                var hi = lookup(v);
                if (hi) { el.setAttribute(bk, v); el.setAttribute(attr, hi); }
            });
        });
    }

    function revertAll() {
        Array.prototype.forEach.call(document.querySelectorAll('span.' + WRAP_CLASS), function (s) {
            s.parentNode.replaceChild(document.createTextNode(s.getAttribute('data-en')), s);
        });
        Array.prototype.forEach.call(document.querySelectorAll('[data-hi-en-placeholder],[data-hi-en-title],[data-hi-en-value]'), function (el) {
            ['placeholder', 'title', 'value'].forEach(function (attr) {
                var bk = 'data-hi-en-' + attr;
                if (el.hasAttribute(bk)) { el.setAttribute(attr, el.getAttribute(bk)); el.removeAttribute(bk); }
            });
        });
    }

    var timer = null;
    function schedule() {
        clearTimeout(timer);
        timer = setTimeout(function () { if (applied) { applyTo(document.body); } }, 50);
    }

    function sync(ev) {
        var hi = isHindiSelected(ev);
        if (hi && !applied) { applied = true; applyTo(document.body); }
        else if (!hi && applied) { applied = false; revertAll(); }
    }

    function start() {
        sync();
        // Capture phase: runs before Google's own handler on the <select>, so
        // our strings are marked translate="no" before Google walks the page.
        document.addEventListener('change', sync, true);
        new MutationObserver(function (muts) {
            if (!applied) { return; }
            for (var i = 0; i < muts.length; i++) {
                var t = muts[i].target;
                var el = t.nodeType === 1 ? t : t.parentNode;
                if (!(el && el.closest && el.closest('.' + WRAP_CLASS))) { schedule(); return; }
            }
        }).observe(document.body, { childList: true, subtree: true });
        setInterval(sync, 1500); // cookie-based changes / initial widget load
    }

    if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', start); } else { start(); }
})();
