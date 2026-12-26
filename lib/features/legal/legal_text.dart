/// The Terms and the Privacy notice (Ken, 2026-12-24), English and Filipino.
/// They must stay TRUE: when the app starts to keep, show or send something
/// else, change both languages here and [legalUpdated].
library;

/// The day this text was last changed.
final legalUpdated = DateTime(2026, 12, 26);

typedef LegalSection = ({String title, List<String> points});

List<LegalSection> privacySections(String language) =>
    language == 'fil' ? _privacyFil : _privacyEn;

List<LegalSection> termsSections(String language) =>
    language == 'fil' ? _termsFil : _termsEn;

const List<LegalSection> _privacyEn = [
  (
    title: 'What we keep about you',
    points: [
      'Your details: name, Gmail, mobile number, address, worker type, job role, payment method, GCash number and language.',
      'Your work: time in, time out, styles, operations, pieces, prices and amounts.',
      'Your payments: requests, dates, amounts, how you were paid and notes.',
      'Changes made to your account or output: what changed, who changed it and when.',
      'When you last used the app.',
      'Admins do not record output and are not paid through the app, but what an admin reviews, changes or pays is recorded.',
    ],
  ),
  (
    title: 'What we use it for',
    points: [
      'To let you sign in and to know the account is yours.',
      'To count your output and work out what you earned.',
      'To pay you, in cash or by GCash.',
      'To correct mistakes and show who changed what.',
      'To make reports and see how production is going.',
      'We do not sell your data and we show no ads.',
    ],
  ),
  (
    title: 'Who can see it',
    points: [
      'You see only your own data.',
      'The admin (Dina) sees the details, output and payments of the employees.',
      'The Super Admin, who runs the system, sees all accounts and records.',
      'Other employees cannot see your data.',
      'The admin and the Super Admin can save reports as PDF or Excel. These have names, output and payments.',
    ],
  ),
  (
    title: 'Where it is kept',
    points: [
      'In an online database run by Supabase, protected by sign-in and access rules.',
      'On your phone: a copy of your own data so the app works without internet, the names and Gmails that signed in on it, and the images of styles and operations that were opened.',
      'If you sign in with Google, Google gives the sign-in service your name, Gmail and a link to your profile picture. We never see your Google password.',
      'The sign-in service also keeps technical records, such as the time and internet address of a sign-in.',
      'When you send a sign-up request, a scrambled form of your internet address is kept for about a day, to stop too many requests.',
      'Emails about your account are sent through Gmail.',
      'When you tap Check for updates, the app asks GitHub for the newest version, and gets the new app there when you download it. GitHub sees your internet address, but none of your data.',
    ],
  ),
  (
    title: 'What the app does not use',
    points: [
      'Your location, contacts, photos, camera, microphone or messages.',
      'Nobody can read your password, not even the Super Admin.',
    ],
  ),
  (
    title: 'How long we keep it',
    points: [
      'Work and payment records are kept, also after you stop working here, because they show what was done and paid.',
      'When you leave, your account can be switched off so nobody can use it.',
      'An account without any work or payment records can be deleted. Your details are then also removed from the list of changes.',
    ],
  ),
  (
    title: 'Your rights',
    points: [
      'Under the Data Privacy Act of 2012 (RA 10173) you may ask what we keep about you, ask for a copy, have mistakes corrected, object, or ask us to remove data we no longer need.',
      'You can change your mobile number, address, payment method, GCash number and language yourself in Profile.',
      'For anything else, ask Dina. You may also go to the National Privacy Commission.',
    ],
  ),
];

const List<LegalSection> _termsEn = [
  (
    title: 'Your account',
    points: [
      'The app is for the employees and admins of Dina\'s Garments. The Super Admin approves every account.',
      'Use only your own account and keep your password to yourself.',
      'On a shared phone, log out when you are done.',
      'Tell Dina if you lose your phone or think someone else used your account.',
    ],
  ),
  (
    title: 'Recording output',
    points: [
      'Record only work you really finished, with the right number of pieces.',
      'You can change your entries until you time out. After that, only the admin can correct them.',
      'When the admin changes your output, you see it in Notifications.',
    ],
  ),
  (
    title: 'Prices and payment',
    points: [
      'The Super Admin sets the price of each operation. Work without a price shows Pending until the price is set.',
      'A payment request holds all your recorded days that are not paid yet.',
      'The app only records payments. The money itself is given in cash or through GCash, outside the app.',
      'If an amount looks wrong, tell Dina.',
    ],
  ),
  (
    title: 'For admins',
    points: [
      'Use the data of employees only for work: checking output, paying and reports.',
      'Keep saved PDF and Excel files safe and share them only with people who need them.',
      'Your reviews, changes and payments are recorded under your name.',
    ],
  ),
  (
    title: 'Using the app',
    points: [
      'The app may be unavailable at times. Work recorded without internet is sent when the connection is back.',
      'You are logged out after 15 days without using the app.',
      'An account that is misused, or whose owner no longer works here, can be switched off.',
    ],
  ),
  (
    title: 'Changes',
    points: [
      'When these terms or the privacy notice change, the date at the top changes too.',
    ],
  ),
];

const List<LegalSection> _privacyFil = [
  (
    title: 'Ano ang itinatago namin tungkol sa iyo',
    points: [
      'Iyong detalye: pangalan, Gmail, numero ng cellphone, tirahan, uri ng manggagawa, trabaho, paraan ng bayad, numero ng GCash at wika.',
      'Iyong gawa: time in, time out, mga style, operation, piraso, presyo at halaga.',
      'Iyong bayad: mga hiling, petsa, halaga, paraan ng bayad at mga tala.',
      'Mga pagbabago sa iyong account o output: ano ang binago, sino ang nagbago at kailan.',
      'Kung kailan mo huling ginamit ang app.',
      'Hindi nagtatala ng output ang mga admin at hindi sila binabayaran sa app, pero itinatala ang sinusuri, binabago at binabayaran nila.',
    ],
  ),
  (
    title: 'Para saan ito ginagamit',
    points: [
      'Para makapag-sign in ka at matiyak na sa iyo ang account.',
      'Para bilangin ang output mo at kuwentahin ang kinita mo.',
      'Para mabayaran ka, cash man o GCash.',
      'Para itama ang mga mali at ipakita kung sino ang nagbago.',
      'Para gumawa ng mga ulat at makita ang takbo ng produksyon.',
      'Hindi namin ibinebenta ang iyong data at walang mga ad.',
    ],
  ),
  (
    title: 'Sino ang nakakakita',
    points: [
      'Sariling data mo lang ang nakikita mo.',
      'Nakikita ng admin (Dina) ang detalye, output at bayad ng mga empleyado.',
      'Nakikita ng Super Admin, na nagpapatakbo ng sistema, ang lahat ng account at talaan.',
      'Hindi nakikita ng ibang empleyado ang data mo.',
      'Puwedeng mag-save ang admin at Super Admin ng mga ulat na PDF o Excel. May mga pangalan, output at bayad ang mga ito.',
    ],
  ),
  (
    title: 'Saan ito nakatago',
    points: [
      'Sa online na database ng Supabase, na protektado ng sign-in at mga tuntunin kung sino ang puwedeng makakita.',
      'Sa iyong cellphone: kopya ng sarili mong data para gumana ang app kahit walang internet, ang mga pangalan at Gmail na nag-sign in dito, at ang mga larawan ng estilo at operasyon na binuksan.',
      'Kung mag-sign in ka gamit ang Google, ibinibigay ng Google sa sign-in service ang iyong pangalan, Gmail at link ng iyong profile picture. Hindi namin nakikita ang password mo sa Google.',
      'May mga teknikal na tala rin ang sign-in service, gaya ng oras at internet address ng pag-sign in.',
      'Kapag nagpadala ka ng hiling sa pag-sign up, itinatago nang mga isang araw ang naka-code na anyo ng iyong internet address, para mapigilan ang sobrang daming hiling.',
      'Ipinapadala sa pamamagitan ng Gmail ang mga email tungkol sa iyong account.',
      'Kapag pinindot mo ang Tingnan kung may update, tinatanong ng app sa GitHub ang pinakabagong bersyon, at doon din kinukuha ang bagong app kapag dina-download mo. Nakikita ng GitHub ang iyong internet address, pero wala sa iyong data.',
    ],
  ),
  (
    title: 'Ano ang hindi ginagamit ng app',
    points: [
      'Ang iyong lokasyon, contacts, mga larawan, camera, mikropono o mga mensahe.',
      'Walang makakabasa ng iyong password, kahit ang Super Admin.',
    ],
  ),
  (
    title: 'Gaano katagal itinatago',
    points: [
      'Itinatago ang mga talaan ng gawa at bayad, kahit hindi ka na nagtatrabaho rito, dahil ipinapakita nito kung ano ang nagawa at nabayaran.',
      'Kapag umalis ka, puwedeng isara ang iyong account para walang makagamit nito.',
      'Puwedeng burahin ang account na walang anumang talaan ng gawa o bayad. Aalisin din noon ang iyong mga detalye sa listahan ng mga pagbabago.',
    ],
  ),
  (
    title: 'Iyong mga karapatan',
    points: [
      'Sa ilalim ng Data Privacy Act of 2012 (RA 10173), puwede mong itanong kung ano ang itinatago namin tungkol sa iyo, humingi ng kopya, magpatama ng mali, tumutol, o hilinging alisin ang data na hindi na kailangan.',
      'Ikaw mismo ang makakapagbago ng iyong numero ng cellphone, tirahan, paraan ng bayad, numero ng GCash at wika sa Profile.',
      'Para sa iba pa, magtanong kay Dina. Puwede ka ring lumapit sa National Privacy Commission.',
    ],
  ),
];

const List<LegalSection> _termsFil = [
  (
    title: 'Iyong account',
    points: [
      'Para sa mga empleyado at admin ng Dina\'s Garments ang app. Ang Super Admin ang nag-aapruba ng bawat account.',
      'Sariling account mo lang ang gamitin at huwag ibigay ang iyong password sa iba.',
      'Kung hiram o pinaghahatian ang cellphone, mag-log out pagkatapos gamitin.',
      'Sabihin kay Dina kung nawala ang cellphone mo o sa tingin mo ay may ibang gumamit ng account mo.',
    ],
  ),
  (
    title: 'Pagtatala ng output',
    points: [
      'Itala lang ang gawang talagang natapos mo, na may tamang bilang ng piraso.',
      'Mababago mo ang mga entry mo hanggang mag-time out ka. Pagkatapos noon, admin na lang ang makakapagtama.',
      'Kapag binago ng admin ang output mo, makikita mo ito sa Notifications.',
    ],
  ),
  (
    title: 'Presyo at bayad',
    points: [
      'Ang Super Admin ang nagtatakda ng presyo ng bawat operation. Ang gawang wala pang presyo ay hindi pa kasama sa halaga hangga\'t walang presyo.',
      'Kasama sa hiling sa bayad ang lahat ng naitala mong araw na hindi pa bayad.',
      'Itinatala lang ng app ang mga bayad. Ibinibigay ang pera sa cash o GCash, sa labas ng app.',
      'Kung sa tingin mo ay mali ang halaga, sabihin kay Dina.',
    ],
  ),
  (
    title: 'Para sa mga admin',
    points: [
      'Gamitin lang ang data ng mga empleyado para sa trabaho: pagsusuri ng output, pagbabayad at mga ulat.',
      'Ingatan ang mga na-save na PDF at Excel at ibahagi lang sa mga taong nangangailangan nito.',
      'Itinatala sa iyong pangalan ang mga sinuri, binago at binayaran mo.',
    ],
  ),
  (
    title: 'Paggamit ng app',
    points: [
      'Maaaring hindi magamit ang app paminsan-minsan. Ipapadala ang gawang naitala nang walang internet kapag bumalik ang koneksyon.',
      'Mala-log out ka pagkatapos ng 15 araw na hindi paggamit ng app.',
      'Puwedeng isara ang account na ginamit sa mali, o kung hindi na nagtatrabaho rito ang may-ari.',
    ],
  ),
  (
    title: 'Mga pagbabago',
    points: [
      'Kapag binago ang mga tuntunin o ang paunawa sa privacy, magbabago rin ang petsa sa itaas.',
    ],
  ),
];
