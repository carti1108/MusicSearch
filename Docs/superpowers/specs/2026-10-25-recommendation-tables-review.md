# 추천 표·시드 아티스트 검토 (#14, Task 15)

> 설계자 초안이다. 사용자가 검토하고 고칠 곳을 알려 주면 반영한다. 승인 전에는 전환(Task 16)하지 않는다.
> 실제 파일: `Back/app/src/main/resources/recommendation/` 의 `genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`, `seed-artists.json`.
> 무드 값은 0~1이고, 곡 무드와 날씨 무드의 코사인으로 곡을 고른다(REC-001). 값의 절대 크기보다 비율이 중요하다.

## 1. 무드 차원 (8개)

| 키 | 뜻 |
| --- | --- |
| `calm` | 차분 |
| `bright` | 밝음 |
| `energetic` | 신남 |
| `sad` | 슬픔 |
| `dreamy` | 몽환 |
| `warm` | 따뜻 |
| `dark` | 어두움 |
| `romantic` | 낭만 |

## 2. 대분류 (21개)와 무드

| 대분류 | 이름 | 무드 | 매핑된 세부장르 수 |
| --- | --- | --- | ---: |
| `pop` | 팝 | 밝음 0.8, 신남 0.5, 낭만 0.3 | 26 |
| `kpop` | K-pop | 신남 0.8, 밝음 0.7 | 4 |
| `jpop` | J-pop | 밝음 0.7, 신남 0.5, 몽환 0.2 | 13 |
| `ballad` | 발라드 | 슬픔 0.8, 낭만 0.6, 차분 0.4 | 5 |
| `rock` | 록 | 신남 0.9, 어두움 0.3 | 33 |
| `indie` | 인디/얼터너티브 | 차분 0.5, 몽환 0.5, 슬픔 0.3, 따뜻 0.2 | 25 |
| `metal` | 메탈 | 신남 1.0, 어두움 0.8 | 16 |
| `hiphop` | 힙합 | 신남 0.8, 어두움 0.4 | 30 |
| `rnb` | R&B | 낭만 0.8, 차분 0.4, 따뜻 0.3 | 11 |
| `soul-funk` | 소울/펑크 | 따뜻 0.7, 신남 0.5, 밝음 0.4 | 16 |
| `electronic` | 일렉트로닉 | 신남 0.7, 몽환 0.4, 어두움 0.2 | 28 |
| `dance` | 댄스/EDM | 신남 1.0, 밝음 0.6 | 25 |
| `jazz` | 재즈 | 차분 0.7, 따뜻 0.6, 낭만 0.4 | 19 |
| `blues` | 블루스 | 슬픔 0.7, 따뜻 0.5, 차분 0.3 | 5 |
| `classical` | 클래식 | 차분 0.9, 몽환 0.3, 슬픔 0.2 | 15 |
| `folk-acoustic` | 포크/어쿠스틱 | 차분 0.7, 따뜻 0.6, 슬픔 0.3 | 15 |
| `country` | 컨트리 | 따뜻 0.8, 밝음 0.5 | 10 |
| `latin` | 라틴 | 신남 0.8, 낭만 0.5, 밝음 0.5 | 20 |
| `reggae` | 레게 | 밝음 0.7, 차분 0.5, 따뜻 0.4 | 6 |
| `ost` | OST/사운드트랙 | 몽환 0.5, 슬픔 0.4, 차분 0.4, 신남 0.2 | 12 |
| `ambient` | 앰비언트 | 차분 1.0, 몽환 0.7 | 10 |

## 3. 세부장르 예외 무드 (25개)

무드가 이름에 드러나는 세부장르는 대분류 무드 대신 이 값을 쓴다.

| 세부장르 | 무드 |
| --- | --- |
| lo-fi | 차분 1.0, 몽환 0.5, 따뜻 0.3 |
| lo-fi hip hop | 차분 1.0, 몽환 0.5, 따뜻 0.3 |
| chillhop | 차분 0.9, 따뜻 0.4, 몽환 0.4 |
| dream pop | 몽환 1.0, 차분 0.5 |
| shoegaze | 몽환 0.9, 어두움 0.3, 슬픔 0.3 |
| chillwave | 몽환 0.8, 차분 0.6, 밝음 0.2 |
| vaporwave | 몽환 0.9, 차분 0.4 |
| synthwave | 신남 0.6, 몽환 0.6, 어두움 0.2 |
| city pop | 밝음 0.7, 낭만 0.5, 몽환 0.3 |
| bossa nova | 차분 0.7, 낭만 0.6, 따뜻 0.5 |
| trip hop | 어두움 0.6, 차분 0.5, 몽환 0.4 |
| downtempo | 차분 0.8, 몽환 0.5 |
| dark ambient | 어두움 1.0, 차분 0.5 |
| post-rock | 몽환 0.7, 슬픔 0.4, 신남 0.3 |
| slowcore | 슬픔 1.0, 차분 0.6 |
| sadcore | 슬픔 1.0, 차분 0.6 |
| emo | 슬픔 0.8, 신남 0.6 |
| gothic rock | 어두움 0.9, 슬픔 0.4 |
| neo soul | 따뜻 0.8, 낭만 0.6, 차분 0.4 |
| bedroom pop | 몽환 0.6, 차분 0.5, 슬픔 0.3 |
| christmas music | 따뜻 1.0, 밝음 0.6 |
| acoustic | 차분 0.7, 따뜻 0.6 |
| new age | 차분 1.0, 몽환 0.5 |
| smooth jazz | 차분 0.9, 낭만 0.5, 따뜻 0.4 |
| piano | 차분 0.8, 슬픔 0.3, 몽환 0.3 |

## 4. 날씨 → 무드 규칙

최종 무드 = 날씨 상태 + 기온 구간 + 시간대 (모두 더함).

| 날씨 상태 | 무드 |
| --- | --- |
| 맑음 (`CLEAR`) | 밝음 1.0, 신남 0.5, 따뜻 0.3 |
| 흐림 (`CLOUDS`) | 차분 0.8, 몽환 0.4, 슬픔 0.2 |
| 비 (`RAIN`) | 차분 0.8, 슬픔 0.6, 낭만 0.3 |
| 이슬비 (`DRIZZLE`) | 차분 0.9, 몽환 0.4, 낭만 0.3 |
| 천둥 (`THUNDERSTORM`) | 어두움 1.0, 신남 0.6 |
| 눈 (`SNOW`) | 따뜻 0.9, 차분 0.6, 몽환 0.4 |
| 안개·연무 (`ATMOSPHERE`) | 몽환 1.0, 차분 0.5, 어두움 0.2 |
| 알 수 없음 (`UNKNOWN`) | 밝음 0.5, 차분 0.5 |

| 기온 구간 | 더하는 무드 |
| --- | --- |
| 5℃ 미만 | 따뜻 0.6, 차분 0.3 |
| 28℃ 이상 | 신남 0.5, 밝음 0.4 |
| 그 사이 | 없음 |

| 시간대 (서버 시각) | 구간 | 더하는 무드 |
| --- | --- | --- |
| 새벽 | 00:00~05:00 | 몽환 0.5, 차분 0.4, 슬픔 0.3 |
| 아침 | 05:00~09:00 | 밝음 0.4, 차분 0.3 |
| 노을 | 17:00~20:00 | 낭만 0.4, 따뜻 0.3, 몽환 0.2 |
| 밤 | 20:00~00:00 | 차분 0.3, 낭만 0.3, 몽환 0.3 |
| 낮 | 09:00~17:00 | 없음 |

## 5. 세부장르 → 대분류 매핑

MusicBrainz 장르 이름(소문자)과 Apple 장르 이름(대문자 시작)을 함께 둔다. 표에 없는 장르는 미분류가 되어 무드 계산에서 빠진다.
초기 적재 뒤 빈도 상위 300개 중 빠진 장르를 보충한다(Task 15 Step 5).

- **팝 (`pop`)**: pop, dance-pop, electropop, synth-pop, art pop, teen pop, pop rock, power pop, indie pop, bedroom pop, dream pop, chamber pop, baroque pop, sophisti-pop, soft rock, adult contemporary, europop, bubblegum pop, hyperpop, pop soul, sunshine pop, Pop, Indie Pop, Adult Contemporary, Pop/Rock, Teen Pop
- **K-pop (`kpop`)**: k-pop, korean pop, K-Pop, Korean Pop
- **J-pop (`jpop`)**: j-pop, city pop, anime, j-rock, visual kei, shibuya-kei, vocaloid, idol, J-Pop, Anime, Japanese Pop, Kayokyoku, kayōkyoku
- **발라드 (`ballad`)**: ballad, k-ballad, power ballad, Ballad, Korean Ballad
- **록 (`rock`)**: rock, hard rock, classic rock, punk rock, pop punk, punk, post-punk, grunge, garage rock, psychedelic rock, progressive rock, blues rock, southern rock, glam rock, rock and roll, rockabilly, surf rock, stoner rock, post-hardcore, hardcore punk, emo, gothic rock, arena rock, heartland rock, britpop, post-grunge, nu metal, Rock, Hard Rock, Punk, Classic Rock, Prog-Rock/Art Rock, Rock & Roll
- **인디/얼터너티브 (`indie`)**: indie rock, alternative rock, indie, indie folk, shoegaze, post-rock, noise pop, lo-fi indie, slowcore, sadcore, math rock, midwest emo, jangle pop, indie surf, neo-psychedelia, art rock, experimental rock, noise rock, new wave, dark wave, Alternative, Indie Rock, College Rock, Korean Indie, Indie Folk
- **메탈 (`metal`)**: heavy metal, metal, thrash metal, death metal, black metal, doom metal, metalcore, deathcore, progressive metal, power metal, alternative metal, symphonic metal, industrial metal, sludge metal, Metal, Heavy Metal
- **힙합 (`hiphop`)**: hip hop, rap, trap, conscious hip hop, hardcore hip hop, west coast hip hop, east coast hip hop, southern hip hop, jazz rap, pop rap, gangsta rap, boom bap, drill, uk drill, grime, cloud rap, emo rap, alternative hip hop, experimental hip hop, abstract hip hop, k-hip hop, korean hip hop, lo-fi hip hop, chillhop, trap soul, Hip-Hop/Rap, Hip-Hop, Rap, Korean Hip-Hop, Underground Rap
- **R&B (`rnb`)**: r&b, contemporary r&b, alternative r&b, neo soul, quiet storm, new jack swing, k-r&b, korean r&b, R&B/Soul, Contemporary R&B, Korean R&B
- **소울/펑크 (`soul-funk`)**: soul, funk, disco, motown, northern soul, southern soul, psychedelic soul, p-funk, boogie, nu-disco, gospel, Soul, Funk, Disco, Gospel, Christian
- **일렉트로닉 (`electronic`)**: electronic, electronica, idm, techno, trance, ambient techno, synthwave, chillwave, vaporwave, trip hop, downtempo, electro, industrial, breakbeat, drum and bass, jungle, dubstep, glitch, witch house, future garage, uk garage, minimal techno, Electronic, Electronica, Techno, Trance, Downtempo, IDM/Experimental
- **댄스/EDM (`dance`)**: dance, edm, house, deep house, tech house, progressive house, electro house, french house, future house, big room house, tropical house, eurodance, hi-nrg, electroclash, club, dancehall, afrobeats, afroswing, amapiano, jersey club, Dance, House, Afrobeats, Afro House, Club/Dance
- **재즈 (`jazz`)**: jazz, smooth jazz, bebop, hard bop, cool jazz, modal jazz, free jazz, jazz fusion, vocal jazz, swing, big band, bossa nova, latin jazz, acid jazz, nu jazz, Jazz, Smooth Jazz, Vocal Jazz, Bossa Nova
- **블루스 (`blues`)**: blues, delta blues, chicago blues, electric blues, Blues
- **클래식 (`classical`)**: classical, baroque, romantic classical, contemporary classical, modern classical, neoclassical, opera, chamber music, minimalism, piano, orchestral, Classical, Opera, Classical Crossover, Piano
- **포크/어쿠스틱 (`folk-acoustic`)**: folk, singer-songwriter, folk rock, contemporary folk, americana, acoustic, folk pop, chamber folk, anti-folk, celtic, freak folk, Singer/Songwriter, Folk, Americana, Acoustic
- **컨트리 (`country`)**: country, country pop, contemporary country, alternative country, bluegrass, outlaw country, country rock, red dirt, Country, Contemporary Country
- **라틴 (`latin`)**: latin, latin pop, reggaeton, latin trap, bachata, salsa, cumbia, merengue, corridos tumbados, regional mexican, banda, dembow, urbano latino, flamenco, Latin, Pop Latino, Urbano latino, Música Mexicana, Reggaeton, Regional Mexicano
- **레게 (`reggae`)**: reggae, roots reggae, dub, ska, rocksteady, Reggae
- **OST/사운드트랙 (`ost`)**: soundtrack, film score, video game music, musical theatre, show tunes, k-drama ost, Soundtrack, Original Score, Video Game, Musicals, TV Soundtrack, Korean OST
- **앰비언트 (`ambient`)**: ambient, dark ambient, drone, new age, space ambient, sleep, meditation, Ambient, New Age, Meditation

## 6. 시드 아티스트 (822명, 해외 580명 = 70%)

iTunes Search(`us` 스토어)로 아티스트당 최대 50곡을 가져온다. 결과의 아티스트 이름이 정규화 기준으로 같아야 채택하므로,
한국·일본 아티스트는 US 스토어의 로마자 표기와 다르면 곡이 들어오지 않는다(적재 뒤 확인).

**해외 · 팝** (83명): Taylor Swift, Ariana Grande, Dua Lipa, Billie Eilish, Olivia Rodrigo, Harry Styles, Ed Sheeran, The Weeknd, Bruno Mars, Lady Gaga, Katy Perry, Rihanna, Beyoncé, Justin Bieber, Sabrina Carpenter, Chappell Roan, Charli xcx, Lorde, Sia, Adele, Shawn Mendes, Camila Cabello, Selena Gomez, Miley Cyrus, Doja Cat, Halsey, Troye Sivan, Tate McRae, Gracie Abrams, Conan Gray, Benson Boone, Teddy Swims, Lewis Capaldi, Sam Smith, Ellie Goulding, Jessie Ware, Carly Rae Jepsen, Kylie Minogue, Madonna, Britney Spears, Christina Aguilera, Kelly Clarkson, P!nk, Meghan Trainor, Charlie Puth, Jason Derulo, Maroon 5, OneRepublic, Coldplay, Imagine Dragons, The Chainsmokers, Lauv, Jeremy Zucker, Alec Benjamin, Ruel, Rex Orange County, Clairo, beabadoobee, girl in red, Laufey, Gayle, Zara Larsson, Tove Lo, Robyn, Mika, Rina Sawayama, Caroline Polachek, Lana Del Rey, Marina, Sufjan Stevens, Michael Jackson, Whitney Houston, Mariah Carey, George Michael, ABBA, Elton John, Billy Joel, Phil Collins, Cyndi Lauper, Prince, Hozier, Noah Kahan, Sombr

**해외 · 인디/얼터너티브** (81명): Arctic Monkeys, The Strokes, Radiohead, Tame Impala, Phoebe Bridgers, boygenius, Mitski, Japanese Breakfast, Snail Mail, Soccer Mommy, Big Thief, Bon Iver, Fleet Foxes, Vampire Weekend, The National, Arcade Fire, Beach House, Cigarettes After Sex, Mac DeMarco, Men I Trust, Still Woozy, Wallows, Hippo Campus, Cage the Elephant, The 1975, Glass Animals, Foals, Two Door Cinema Club, Phoenix, MGMT, Alvvays, Slowdive, My Bloody Valentine, Mazzy Star, Cocteau Twins, The Smiths, The Cure, Joy Division, New Order, Pixies, Sonic Youth, Pavement, Modest Mouse, Death Cab for Cutie, The Shins, Interpol, Yeah Yeah Yeahs, LCD Soundsystem, Grizzly Bear, Animal Collective, Car Seat Headrest, Alex G, Mk.gee, Faye Webster, Weyes Blood, Angel Olsen, Sharon Van Etten, Lucy Dacus, Julien Baker, Wednesday, Water From Your Eyes, Black Country, New Road, Fontaines D.C., IDLES, Wet Leg, The Last Dinner Party, Florence + The Machine, Bombay Bicycle Club, Mount Kimbie, Explosions in the Sky, Sigur Rós, Mogwai, Khruangbin, Cuco, The Marías, Dayglow, Peach Pit, Current Joys, TV Girl, Duster, Have a Nice Life

**해외 · 록/메탈** (66명): Queen, The Beatles, The Rolling Stones, Led Zeppelin, Pink Floyd, AC/DC, Guns N' Roses, Nirvana, Foo Fighters, Red Hot Chili Peppers, Pearl Jam, Soundgarden, Oasis, Blur, Green Day, blink-182, Paramore, My Chemical Romance, Fall Out Boy, Linkin Park, Muse, The Killers, Kings of Leon, The White Stripes, The Black Keys, Queens of the Stone Age, Rage Against the Machine, System of a Down, Deftones, Tool, Bring Me the Horizon, Metallica, Iron Maiden, Black Sabbath, Slipknot, Gojira, Ghost, Sleep Token, Avenged Sevenfold, Pantera, Megadeth, Judas Priest, Spiritbox, Turnstile, Architects, Fleetwood Mac, Eagles, Bruce Springsteen, David Bowie, U2, R.E.M., The Doors, Jimi Hendrix, The Who, Bon Jovi, Aerosmith, Def Leppard, Journey, Toto, The Police, Weezer, Incubus, Thirty Seconds to Mars, Royal Blood, Greta Van Fleet, Måneskin

**해외 · 힙합** (65명): Kendrick Lamar, Drake, J. Cole, Travis Scott, Kanye West, Jay-Z, Eminem, Nas, Tyler, The Creator, Frank Ocean, Mac Miller, A$AP Rocky, Future, Lil Uzi Vert, 21 Savage, Metro Boomin, Playboi Carti, Lil Wayne, Nicki Minaj, Cardi B, Megan Thee Stallion, Doechii, Childish Gambino, Chance the Rapper, Joey Bada$$, Denzel Curry, JID, Earl Sweatshirt, Vince Staples, Run The Jewels, Outkast, A Tribe Called Quest, De La Soul, MF DOOM, Madvillain, Wu-Tang Clan, The Notorious B.I.G., 2Pac, Snoop Dogg, Dr. Dre, Lauryn Hill, Common, Mos Def, Little Simz, Dave, Stormzy, Central Cee, Skepta, Post Malone, Juice WRLD, XXXTENTACION, Lil Peep, Don Toliver, Gunna, Young Thug, Lil Baby, Baby Keem, Isaiah Rashad, Saba, Noname, Smino, Freddie Gibbs, Pusha T, Logic, Macklemore

**해외 · R&B/소울** (55명): SZA, Daniel Caesar, H.E.R., Summer Walker, Jhené Aiko, Brent Faiyaz, Giveon, Kehlani, Steve Lacy, Victoria Monét, Usher, Chris Brown, Ne-Yo, Alicia Keys, John Legend, Miguel, Khalid, 6LACK, Bryson Tiller, PARTYNEXTDOOR, Ari Lennox, Snoh Aalegra, Lucky Daye, Masego, Tems, Cleo Sol, Sault, Erykah Badu, D'Angelo, Maxwell, Anderson .Paak, Silk Sonic, Leon Bridges, Raphael Saadiq, Sade, Amy Winehouse, Marvin Gaye, Stevie Wonder, Aretha Franklin, Al Green, Otis Redding, Sam Cooke, Earth, Wind & Fire, Chic, Kool & The Gang, Bee Gees, Donna Summer, Parliament, Vulfpeck, Jamiroquai, Lizzo, Janelle Monáe, Solange, FKA twigs, Kali Uchis

**해외 · 일렉트로닉/댄스** (64명): Daft Punk, Justice, Calvin Harris, David Guetta, Avicii, Swedish House Mafia, Kygo, Martin Garrix, Zedd, Marshmello, Skrillex, Diplo, Disclosure, Fred again.., Four Tet, Jamie xx, Bonobo, Caribou, Flume, ODESZA, Porter Robinson, Madeon, Kaytranada, Purple Disco Machine, Fisher, Chris Lake, John Summit, Peggy Gou, Charlotte de Witte, Aphex Twin, Boards of Canada, Burial, Massive Attack, Portishead, Moby, The Chemical Brothers, The Prodigy, Underworld, Air, Röyksopp, Kraftwerk, Depeche Mode, Pet Shop Boys, Gorillaz, M83, Chvrches, Rüfüs Du Sol, Lane 8, Tycho, Nils Frahm, Jon Hopkins, Floating Points, Overmono, Barry Can't Swim, Anyma, Black Coffee, Bicep, Kavinsky, The Midnight, FM-84, Nujabes, J Dilla, Tom Misch, Jordan Rakei

**해외 · 재즈/블루스** (45명): Miles Davis, John Coltrane, Bill Evans, Chet Baker, Thelonious Monk, Charles Mingus, Dave Brubeck, Herbie Hancock, Duke Ellington, Ella Fitzgerald, Billie Holiday, Nina Simone, Sarah Vaughan, Louis Armstrong, Stan Getz, Antônio Carlos Jobim, João Gilberto, Norah Jones, Diana Krall, Gregory Porter, Kamasi Washington, Robert Glasper, Esperanza Spalding, Snarky Puppy, BADBADNOTGOOD, GoGo Penguin, Tigran Hamasyan, Ezra Collective, Nubya Garcia, Samara Joy, Cécile McLorin Salvant, Jacob Collier, Michael Bublé, Frank Sinatra, Nat King Cole, B.B. King, Muddy Waters, John Lee Hooker, Robert Johnson, Etta James, Stevie Ray Vaughan, Gary Clark Jr., Joe Bonamassa, Eric Clapton, Christone "Kingfish" Ingram

**해외 · 클래식/앰비언트/OST** (38명): Ludovico Einaudi, Max Richter, Ólafur Arnalds, Yiruma, Hans Zimmer, John Williams, Ennio Morricone, Joe Hisaishi, Ryuichi Sakamoto, Philip Glass, Arvo Pärt, Erik Satie, Claude Debussy, Frédéric Chopin, Johann Sebastian Bach, Wolfgang Amadeus Mozart, Ludwig van Beethoven, Pyotr Ilyich Tchaikovsky, Yo-Yo Ma, Lang Lang, Seong-Jin Cho, Brian Eno, Stars of the Lid, Hammock, Helios, Goldmund, Hania Rani, Johann Johannsson, Ludwig Göransson, Justin Hurwitz, Alan Silvestri, Howard Shore, Ramin Djawadi, Nobuo Uematsu, Koji Kondo, C418, Lena Raine, Toby Fox

**해외 · 포크/컨트리** (38명): Bob Dylan, Joni Mitchell, Simon & Garfunkel, Nick Drake, Elliott Smith, Iron & Wine, José González, Damien Rice, Ben Howard, Passenger, Mumford & Sons, The Lumineers, Of Monsters and Men, Novo Amor, Gregory Alan Isakov, Zach Bryan, Morgan Wallen, Luke Combs, Chris Stapleton, Kacey Musgraves, Dolly Parton, Johnny Cash, Willie Nelson, Shania Twain, Carrie Underwood, Luke Bryan, Kane Brown, Lainey Wilson, Ella Langley, Jelly Roll, Tyler Childers, Sturgill Simpson, Jason Isbell, Brandi Carlile, Margo Price, Shaboozey, Megan Moroney, Bailey Zimmerman

**해외 · 라틴/레게/아프로** (45명): Bad Bunny, J Balvin, Karol G, Rosalía, Shakira, Peso Pluma, Feid, Rauw Alejandro, Ozuna, Daddy Yankee, Maluma, Anitta, Becky G, Myke Towers, Grupo Frontera, Natanael Cano, Fuerza Regida, Junior H, Romeo Santos, Marc Anthony, Celia Cruz, Buena Vista Social Club, Natalia Lafourcade, Mon Laferte, Bomba Estéreo, Gustavo Cerati, Soda Stereo, Bob Marley & The Wailers, Peter Tosh, Toots and the Maytals, Damian Marley, Chronixx, Protoje, Koffee, Sean Paul, Shaggy, UB40, Burna Boy, Wizkid, Davido, Rema, Ayra Starr, Asake, Tyla, Fela Kuti

**일본 · J-pop/록** (60명): YOASOBI, Kenshi Yonezu, Aimyon, Official HIGE DANdism, King Gnu, Mrs. GREEN APPLE, Vaundy, Fujii Kaze, Ado, LiSA, Eve, Yorushika, ZUTOMAYO, back number, Spitz, Mr.Children, Tokyo Jihen, RADWIMPS, Bump of Chicken, ONE OK ROCK, Sakanaction, Perfume, Kyary Pamyu Pamyu, Hoshino Gen, Suchmos, Lucky Tapes, Kirinji, Tatsuro Yamashita, Mariya Takeuchi, Anri, Taeko Ohnuki, Miki Matsubara, Yellow Magic Orchestra, Cornelius, Fishmans, Number Girl, Kana-Boon, Aimer, milet, Uru, Creepy Nuts, imase, Tatsuya Kitani, tuki., Atarashii Gakko!, Number_i, Snow Man, Arashi, Nogizaka46, Yuika, Sheena Ringo, Hikaru Utada, ReoNa, Hitsujibungaku, Kroi, Lamp, Toe, Mili, Yoh Kamiyama, Daoko

**한국 · K-pop** (67명): BTS, BLACKPINK, TWICE, NewJeans, IVE, LE SSERAFIM, aespa, Stray Kids, SEVENTEEN, (G)I-DLE, Red Velvet, EXO, SHINee, NCT 127, NCT DREAM, ENHYPEN, TOMORROW X TOGETHER, ITZY, NMIXX, ILLIT, BABYMONSTER, RIIZE, ZEROBASEONE, BOYNEXTDOOR, TWS, KISS OF LIFE, fromis_9, MAMAMOO, Girls' Generation, BIGBANG, 2NE1, Wonder Girls, f(x), SISTAR, Apink, GFRIEND, OH MY GIRL, WINNER, iKON, MONSTA X, ATEEZ, THE BOYZ, DAY6, Jungkook, Jimin, V, RM, SUGA, j-hope, Jennie, ROSÉ, Jisoo, Taeyeon, Taemin, Baekhyun, Chung Ha, Sunmi, HyunA, Hwasa, Jessi, Somi, KATSEYE, Meovv, QWER, LUCY, N.Flying, ONEWE

**한국 · 발라드/포크** (40명): IU, Sung Si Kyung, Kim Bum Soo, Naul, Lee Moon Sae, Shin Seung Hun, Yoon Jong Shin, Paul Kim, Lee Mujin, BOL4, 10cm, AKMU, Davichi, Baek Ji Young, Gummy, Ailee, Lim Young Woong, Lee Juck, Kim Kwang Seok, Yoon Do Hyun, Car, the garden, Jukjae, Sam Kim, Jung Seung Hwan, Lee Hi, Heize, Younha, Lee Sun Hee, Toy, Kim Dong Ryul, Park Hyo Shin, Jang Beom June, MeloMance, Big Naughty, Lim Jae Hyun, Lee Seok Hoon, Kim Feel, Jeong Joon Il, Wheesung, BTOB

**한국 · 힙합/R&B** (38명): Epik High, Zion.T, Crush, Dean, Jay Park, pH-1, Sik-K, Simon Dominic, Loco, GRAY, Code Kunst, Woo Won Jae, Changmo, Ash Island, Beenzino, The Quiett, Dok2, Zico, Mino, BewhY, Leellamarz, Lee Young Ji, Jamie, Colde, offonoff, Hoody, SURAN, Jvcki Wai, Paloalto, E SENS, Dynamic Duo, Primary, Giriboy, Kim Hyo Eun, Coogie, Lil Boi, Sole, Yerin Baek

**한국 · 인디/록** (37명): Hyukoh, Jannabi, The Black Skirts, Se So Neon, Silica Gel, Cherry Filter, Nell, Lucid Fall, Busker Busker, Standing Egg, Hoppipolla, The Rose, Daybreak, Guckkasten, Jaurim, YB, No Brain, Crying Nut, Kiha & The Faces, Peppertones, Glen Check, Say Sue Me, Wave to Earth, Lee Jin Ah, Lee Sora, Sunwoo Jung A, So!YoON!, Bye Bye Badman, Galaxy Express, Jambinai, Parannoul, Asian Glow, Kim Sawol, Cifika, Choi Baek Ho, Kwon Jin Ah, Damons Year

## 7. Discogs 장르·스타일 매핑 (ADR-0011로 추가)

Discogs 덤프의 장르·스타일 이름 중 위 표에 없던 것을 대분류에 붙였다. 표기가 같은 이름(소문자 기준)은 위 표를 그대로 쓴다.

- **`pop`**: Vocal, Children's, Novelty
- **`jpop`**: Anison, Enka
- **`ballad`**: Trot
- **`rock`**: Prog Rock, Hardcore, Glam, Mod, Beat, Psychobilly
- **`indie`**: Post Rock, Lo-Fi, Noise, Krautrock, Coldwave, Darkwave
- **`metal`**: Thrash, Speed Metal
- **`hiphop`**: Gangsta, Conscious, Thug Rap, Instrumental, Horrorcore, Bass Music, G-Funk, Crunk, Hyphy, Bounce
- **`rnb`**: RnB/Swing, Rhythm & Blues
- **`soul-funk`**: Funk / Soul, Afrobeat, P.Funk, Free Funk, Minneapolis Sound
- **`electronic`**: Experimental, Abstract, Drum n Bass, Leftfield, EBM, Future Jazz
- **`dance`**: Euro House, Future Bass, Hardstyle, Euro-Disco, Italodance, Hi NRG, Garage House
- **`jazz`**: Contemporary Jazz, Soul-Jazz, Fusion, Post Bop, Easy Listening, Bossanova, Modal, Lounge
- **`classical`**: Neo-Classical, Romantic, Contemporary, Brass & Military, Choral, Impressionist
- **`folk-acoustic`**: Folk, World, & Country, Chanson
- **`country`**: Honky Tonk
- **`latin`**: Bolero, MPB, Samba, Tango, Corrido, Ranchera, Norteño
- **`reggae`**: Lovers Rock, Reggae-Pop
- **`ost`**: Stage & Screen, Score, Musical, Theme
- **`ambient`**: Field Recording

표에 이미 다른 대분류로 있어 그대로 둔 이름: Ballad: 표=ballad, Discogs 안=pop (표 유지); Alternative Rock: 표=indie, Discogs 안=rock (표 유지); Indie Pop: 표=pop, Discogs 안=indie (표 유지); Dream Pop: 표=pop, Discogs 안=indie (표 유지); Post-Punk: 표=rock, Discogs 안=indie (표 유지); Nu Metal: 표=rock, Discogs 안=metal (표 유지); Synth-pop: 표=pop, Discogs 안=electronic (표 유지); UK Garage: 표=electronic, Discogs 안=dance (표 유지); Blues Rock: 표=rock, Discogs 안=blues (표 유지)

## 8. Discogs 표기 맞춤 (2026-10-26 덤프 전체 조사)

시드 이름을 Discogs가 쓰는 표기로 바꿨다. 동명이인은 `이름 (번호)`로 고른다(REC-001 선택 기준). 근거는 변형별 장르·활동 연도다.

- **동명이인·번호 지정 (98명)**: Solange → `Solange (2)`, Justice → `Justice (3)`, GRAY → `Gray (2)`, Dave → `Dave (403)`, Mika → `MIKA (8)`, Logic → `Logic (27)`, Mino → `Mino (14)`, Eve → `Eve (57)`, Oasis → `Oasis (2)`, Ghost → `Ghost (32)`, Saba → `Saba (14)`, Dynamic Duo → `Dynamic Duo (12)`, V → `V (37)`, Incubus → `Incubus (2)`, Passenger → `Passenger (10)`, Loco → `Loco (38)`, THE BOYZ → `The Boyz (15)`, ROSÉ → `Rosé (2)`, iKON → `iKON (24)`, Future → `Future (4)`, Crush → `Crush (30)`, Noname → `Noname (18)`, LiSA → `LiSA (68)`, Disclosure → `Disclosure (3)`, pH-1 → `pH-1 (2)`, Tool → `Tool (2)`, The Rose → `The Rose (7)`, Marina → `Marina (75)`, Chris Brown → `Chris Brown (4)`, Primary → `Primary (4)`, Steve Lacy → `Steve Lacy (4)`, Toy → `Toy (23)`, Nell → `Nell (7)`, Red Velvet → `Red Velvet (3)`, John Williams → `John Williams (4)`, WINNER → `Winner (11)`, Tycho → `Tycho (3)`, SUGA → `Suga (14)`, KISS OF LIFE → `Kiss Of Life (2)`, Fisher → `Fisher (16)`, Zico → `Zico (8)`, EXO → `Exo (12)`, Silica Gel → `Silica Gel (4)`, Perfume → `Perfume (2)`, Marshmello → `Marshmello (2)`, SEVENTEEN → `Seventeen (6)`, Gojira → `Gojira (2)`, Dean → `Dean (45)`, Duster → `Duster (2)`, Miguel → `Miguel (67)`, Adele → `Adele (3)`, Jessi → `Jessi (8)`, Alex G → `Alex G (2)`, TWICE → `Twice (25)`, Architects → `Architects (2)`, IVE → `Ive (16)`, Royal Blood → `Royal Blood (6)`, Wednesday → `Wednesday (10)`, Sam Smith → `Sam Smith (12)`, Peach Pit → `Peach Pit (3)`, Paloalto → `Paloalto (2)`, Rosalía → `Rosalía (3)`, Ado → `Ado (18)`, Wizkid → `Wizkid (4)`, H.E.R. → `H.E.R. (2)`, Tyla → `Tyla (6)`, QWER → `QWER (4)`, No Brain → `No Brain (2)`, Khalid → `Khalid (16)`, Lamp → `Lamp (7)`, Arashi → `Arashi (2)`, Jelly Roll → `Jelly Roll (3)`, Mili → `Mili (5)`, Paul Kim → `Paul Kim (11)`, Anyma → `Anyma (5)`, Koffee → `Koffee (4)`, Jennie → `Jennie (8)`, Hoody → `Hoody (6)`, Cuco → `Cuco (6)`, ReoNa → `Reona (2)`, ILLIT → `Illit (2)`, Ben Howard → `Ben Howard (2)`, Gayle → `Gayle (8)`, Uru → `Uru (4)`, IU → `IU (3)`, Young Thug → `Young Thug (2)`, The Midnight → `The Midnight (2)`, Snail Mail → `Snail Mail (2)`, Daniel Caesar → `Daniel Caesar (2)`, SURAN → `Suran (2)`, Clairo → `Clairo (2)`, ATEEZ → `Ateez (2)`, Dayglow → `Dayglow (2)`, ITZY → `Itzy (2)`, Laufey → `Laufey (2)`, Snow Man → `Snow Man (3)`, Coogie → `Coogie (2)`, TWS → `TWS (4)`

- **원문 표기 (57명)**: The Notorious B.I.G. → `Notorious B.I.G.`, TOMORROW X TOGETHER → `TXT (5)`, RM → `Rap Monster`, Jamie → `박지민`, Sole → `SOLE (10)`, Hikaru Utada → `Utada Hikaru`, Iron & Wine → `Iron And Wine`, Thirty Seconds to Mars → `30 Seconds To Mars`, Toots and the Maytals → `Toots & The Maytals`, Florence + The Machine → `Florence And The Machine`, Girls' Generation → `소녀시대`, A$AP Rocky → `ASAP Rocky`, Kyary Pamyu Pamyu → `きゃりーぱみゅぱみゅ`, Jambinai → `잠비나이`, Shin Seung Hun → `신승훈`, Busker Busker → `버스커 버스커`, Lee Sora → `이소라`, Lee Sun Hee → `이선희`, Choi Baek Ho → `최백호`, Hoshino Gen → `Gen Hoshino`, Yoon Jong Shin → `윤종신`, Younha → `윤하`, Nogizaka46 → `乃木坂46`, AKMU → `Akdong Musician`, Kim Bum Soo → `김범수`, Taeyeon → `태연`, The Black Skirts → `검정치마`, Lee Moon Sae → `이문세`, Kwon Jin Ah → `권진아`, Naul → `나얼`, Wheesung → `Whee Sung`, Hitsujibungaku → `羊文学`, JID → `J.I.D`, Atarashii Gakko! → `新しい学校のリーダーズ`, Kiha & The Faces → `장기하와 얼굴들`, Sung Si Kyung → `성시경`, Yorushika → `ヨルシカ`, Yerin Baek → `Baek Ye Rin`, Jung Seung Hwan → `정승환`, Sunwoo Jung A → `선우정아`, Jukjae → `적재`, Kim Dong Ryul → `김동률`, ZUTOMAYO → `ずっと真夜中でいいのに。`, Official HIGE DANdism → `Official髭男dism`, Fujii Kaze → `藤井風`, Jannabi → `잔나비`, BOL4 → `볼빨간사춘기`, Lim Young Woong → `임영웅`, Yoon Do Hyun → `윤도현`, Parannoul → `파란노을`, Yoh Kamiyama → `神山羊`, Kim Hyo Eun → `김효은`, Jeong Joon Il → `정준일`, Tatsuya Kitani → `キタニタツヤ`, Jang Beom June → `장범준`, Sam Kim → `샘김`, Lee Seok Hoon → `이석훈`

- **Discogs에서 찾지 못함**: Yuika, Sheena Ringo, Chung Ha, Lim Jae Hyun, Woo Won Jae (이름 그대로 두어도 곡이 들어오지 않을 뿐 해는 없다)
- **판단 보류**: LUCY, Daybreak, YB(맞는 변형 없음), Black Coffee(번호 없는 쪽이 남아공 DJ인지 불확실), f(x)(괄호가 정규화로 지워져 'F'와 섞일 위험), toe(번호 없는 쪽 유지)
