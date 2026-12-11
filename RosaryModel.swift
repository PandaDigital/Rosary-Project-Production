// RosaryModel.swift
// Shared between the main app target and the Widget Extension target.
// In Xcode -> File Inspector -> Target Membership: check BOTH targets.

import SwiftUI

// MARK: - Mystery

struct Mystery: Identifiable {
    let id = UUID()
    let number: String
    let title: String
    let virtue: String
    let body: [String]
    let prayer: String
}

// MARK: - Mystery Type

enum MysteryType: String, CaseIterable, Identifiable {
    case glorious
    case joyful
    case sorrowful
    case luminous
    case advent
    case christmas
    case stJoseph
    case adoration

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .glorious:  return "The Glorious Mysteries"
        case .joyful:    return "The Joyful Mysteries"
        case .sorrowful: return "The Sorrowful Mysteries"
        case .luminous:  return "The Luminous Mysteries"
        case .advent:    return "The Advent Mysteries"
        case .christmas: return "The Christmas Mysteries"
        case .stJoseph:  return "The St. Joseph Mysteries"
        case .adoration:  return "The Adoration Mysteries"
        }
    }

    var shortName: String {
        switch self {
        case .glorious:  return "Glorious"
        case .joyful:    return "Joyful"
        case .sorrowful: return "Sorrowful"
        case .luminous:  return "Luminous"
        case .advent:    return "Advent"
        case .christmas: return "Christmas"
        case .stJoseph:  return "St. Joseph"
        case .adoration:  return "Adoration"
        }
    }

    var subtitle: String {
        switch self {
        case .glorious:  return "Resurrection, Ascension, and Heavenly Glory"
        case .joyful:    return "The Incarnation and Early Life of Christ"
        case .sorrowful: return "The Passion and Death of Our Lord"
        case .luminous:  return "The Public Ministry of Christ"
        case .advent:    return "Waiting in Hope for the Coming of the Lord"
        case .christmas: return "The Nativity and Manifestation of Christ"
        case .stJoseph:  return "The Hidden Life of the Holy Family"
        case .adoration:  return "The Real Presence"
        }
    }

    var days: String {
        switch self {
        case .glorious:  return "Sunday / Wednesday"
        case .joyful:    return "Monday / Saturday"
        case .sorrowful: return "Tuesday / Friday"
        case .luminous:  return "Thursday"
        case .advent:    return "Sundays of Advent"
        case .christmas: return "Christmas Day"
        case .stJoseph:  return "St. Joseph's Mystery"
        case .adoration:  return "Adoration Mystery"
        }
    }

    var accent: Color {
        switch self {
        case .glorious:  return Color(hex: "#a87dc2")
        case .joyful:    return Color(hex: "#4a9eda")
        case .sorrowful: return Color(hex: "#c0392b")
        case .luminous:  return Color(hex: "#d4af37")
        case .advent:    return Color(hex: "#e7676e")
        case .christmas: return Color(hex: "#00855e")
        case .stJoseph:  return Color(hex: "#3b7eae")
        case .adoration:  return Color(hex: "#f3e5ab")
        }
    }

    var mysteries: [Mystery] {
        switch self {
        case .glorious:  return Mystery.glorious
        case .joyful:    return Mystery.joyful
        case .sorrowful: return Mystery.sorrowful
        case .luminous:  return Mystery.luminous
        case .advent:    return Mystery.advent
        case .christmas: return Mystery.christmas
        case .stJoseph:  return Mystery.stJoseph
        case .adoration:  return Mystery.adoration
        }
    }
}

// MARK: - Day Logic

func todaysMysteryType(on today: Date = Date(), calendar: Calendar = .current) -> MysteryType {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = calendar.timeZone
    let feastDate = gregorian.dateComponents([.month, .day], from: today)
    if (feastDate.month == 3 && feastDate.day == 19) || (feastDate.month == 5 && feastDate.day == 1) {
        return .stJoseph
    }

    let month = calendar.component(.month, from: today)
    let day   = calendar.component(.day,   from: today)
    if month == 12 && day == 25 {
        return .christmas
    }

    if isAdventSunday(date: today, calendar: calendar) {
        return .advent
    }

    let weekday = calendar.component(.weekday, from: today)
    switch weekday {
    case 1: return .glorious
    case 2: return .joyful
    case 3: return .sorrowful
    case 4: return .glorious
    case 5: return .luminous
    case 6: return .sorrowful
    case 7: return .joyful
    default: return .glorious
    }
}

private func isAdventSunday(date: Date, calendar: Calendar) -> Bool {
    guard calendar.component(.weekday, from: date) == 1 else { return false }
    let adventSundays = adventSundaysFor(year: calendar.component(.year, from: date),
                                         calendar: calendar)
    return adventSundays.contains { calendar.isDate($0, inSameDayAs: date) }
}

private func adventSundaysFor(year: Int, calendar: Calendar) -> [Date] {
    var components    = DateComponents()
    components.year   = year
    components.month  = 11
    components.day    = 30
    guard let nov30 = calendar.date(from: components) else { return [] }

    let weekday = calendar.component(.weekday, from: nov30)
    let daysToSunday: Int
    if weekday == 1 {
        daysToSunday = 0
    } else if weekday <= 4 {
        daysToSunday = -(weekday - 1)
    } else {
        daysToSunday = 8 - weekday
    }

    guard let firstAdvent = calendar.date(byAdding: .day, value: daysToSunday, to: nov30) else { return [] }

    return (0..<4).compactMap { week in
        calendar.date(byAdding: .weekOfYear, value: week, to: firstAdvent)
    }
}

// MARK: - Mystery Data

extension Mystery {

    // MARK: Glorious

    static let glorious: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Resurrection",
            virtue: "Faith",
            body: [
                "On the third day, Jesus fulfilled the promise of the Resurrection by conquering death and opening the way to eternal life. On the Sunday after the Crucifixion, Jesus's disciples arrived at the tomb to anoint his body, but instead found an angel who told them, *\"He is risen.\"* From this moment on, Jesus appeared to his closest followers and instructed them to deliver the news of his Resurrection to the world.",
                "I imagine the wonder and happiness the apostles felt when Jesus came to them, risen from the dead. The initial disbelief at seeing Him alive and in the flesh. The joy and elation of their comprehension that the Son of God had conquered Death. And that wonderful moment when Mary sees and holds her Son again."
            ],
            prayer: "I pray for faith that I too may one day be with Jesus."
        ),
        Mystery(
            number: "Second",
            title: "The Ascension",
            virtue: "Hope",
            body: [
                "For forty days, our Lord stayed with the apostles. He prayed, cooked, ate, and spoke to them of the Kingdom of Heaven. He had conquered death. He tells them to go and spread the Good News of His Resurrection and of God's love for us. ",
                "And then, in front of them, He ascended into heaven.",
                "I imagine the disciples watching in wonderment and awe as Jesus bodily ascends into Heaven. In that moment, their hearts were filled with joy, hope, and uncertainty, but their spirits were committed to evangelizing the world. "
            ],
            prayer: "I pray for hope when I don’t know the way forward or when times seem dark."
        ),
        Mystery(
            number: "Third",
            title: "The Descent of the Holy Spirit",
            virtue: "Wisdom",
            body: [
                "For ten days Mary and the Apostles hid in the upper room, praying and waiting for the messenger that Jesus said he would send. At first, the waiting was easy, as our Lord had filled them with hope and promise. After a few days, everyone except our Blessed Mother began to worry and grow anxious. Soon after, fear and uncertainty about what lay ahead set in.",
                "But when the day of Pentecost came, a rushing wind sounded, and tongues of fire appeared. The Holy Spirit, the Advocate Jesus had promised, came upon them and filled them so they might ***\"Go into all the world and preach the gospel to the whole creation.***\"",
                "I imagine the wonderment each apostle felt as they could speak in other languages, knowing they could now spread the good news to all mankind.  I imagine the elation they felt as they came to understand Jesus's teachings about the Father and the Kingdom of Heaven, and their wonder as they understood the importance of their mission to evangelize the world. "
            ],
            prayer: "I pray that the Holy Spirit fills me with the wisdom and wonder of the Good News of Jesus Christ."
        ),
        Mystery(
            number: "Fourth",
            title: "The Assumption",
            virtue: "Devotion to Mary",
            body: [
                "When Mary's time on earth had come to an end, she is assumed into heaven, body and soul. She is welcomed into Heaven and united with Jesus in glory. From her rightful place beside her Son, she continues to intercede and guide the faithful through prayer.",
                "I imagine her happiness at being reunited with her Son and fully sharing in God's presence. I imagine her great peace, happiness, and fulfillment after a lifetime of faith and devotion."
            ],
            prayer: "I pray for Mary's intercession in growing closer to Jesus. She will keep pointing the way toward her Son."
        ),
        Mystery(
            number: "Fifth",
            title: "The Coronation of Mary",
            virtue: "Eternal Happiness",
            body: [
                "Mary is the Queen of Heaven and Earth because of her obedience and faithfulness to God's plan. Mary suffered on earth, but her reward in heaven is great.If asked she will help us in all aspects of our life.",
                "I imagine Mary watching over us with love and compassion, rejoicing whenever we turn to her for help. She will guide us closer to God through her intercession and love."
            ],
            prayer: "I pray for eternal happiness through the intercession of Mary."
        )
    ]

    // MARK: Joyful

    static let joyful: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Annunciation",
            virtue: "Humility",
            body: [
                "Mary said *yes*. With her fiat, Mary places God's will above her own. Mary will experience great joy in the birth of our Lord, the heartbreak at his crucifixion, and the bliss of her Son's resurrection.",
                "I imagine her kneeling before the archangel Gabriel, his hands in hers, as he reveals God's magnificent plan. She softly whispers, *\"Yes\"*, fully aware that her life is forever changed. Embracing God's will, she gives her fiat, setting the stage for the world's salvation.",            ],
            prayer: "I pray that I can put God’s will before my own."
        ),
        Mystery(
            number: "Second",
            title: "The Visitation",
            virtue: "Love of Neighbor",
            body: [
                "Mary, newly pregnant, journeys to see her cousin Elizabeth. After days of travel, Elizabeth greets her and, feeling her child leap in her womb, exclaims to  Mary, *\"Most blessed are you among women, and blessed is the fruit of your womb.\"*",
                "Hearing Elizabeth's greeting, Mary speaks her Magnificat. Aware that God has blessed them, she spends several months helping Elizabeth during her pregnancy.",
                "I imagine Mary taking care of everyday tasks so that Elizabeth can rest during her third trimester, when pregnancy can feel especially tough. Even though she, too, may be feeling exhausted, Mary continues to care for her cousin. I imagine them sitting together, sharing their joy, worry, and wonder about the lives their children will lead."
            ],
            prayer: "I pray that I can serve as Mary did."
        ),
        Mystery(
            number: "Third",
            title: "The Birth of Our Lord",
            virtue: "Reliance on God",
            body: [
                "Mary and Joseph find themselves far from home, as the time for her to give birth draws nears, they are anxious, worried and fearful. Finding no room available to them, they lean on their deep faith for comfort. They find solace that God is with them and will protect them. They are led by God to a humble stable, a warm and safe refuge where Mary can give birth to our Savior.",
                "I imagine their fear and anxiety, but also their faith that God is with them. I imagine their sense of relief when they are safe and their joy when Jesus is born. I imagine the fear of the shepherds when the angel of the Lord announced our Savior's birth, and after meeting infant Jesus,their happinesss in proclaiming the Messiah's birth to the world."
            ],
            prayer: "I pray for the grace to depend on God completely."
        ),
        Mystery(
            number: "Fourth",
            title: "The Presentation in the Temple",
            virtue: "Obedience",
            body: [
                "Mary and Joseph bring their newborn son to the temple to offer a sacrifice. There, the righteous and devout Simeon, who had waited many years to meet the Messiah, took the infant into his arms, blessed God, and told Mary and Joseph that this child was salvation.",
                "I imagine Simeon's joy in holding Jesus, the Christ that God had promised. I imagine him raising his eyes to heaven in thanks. I imagine his warning to Mary that her own heart would be pierced, and their fear from Simeon's warning. I imagine, their comfort, as their trust in God's plan soothes them."
            ],
            prayer: "I pray for trust in God’s plan and patience in waiting for it to unfold."
        ),
        Mystery(
            number: "Fifth",
            title: "Finding in the Temple",
            virtue: "Joy in Finding Jesus",
            body: [
                "The Holy Family returned to Jerusalem every year for Passover. During one return trip, Mary and Joseph searched for Jesus in the caravan home but could not find him. After three days of searching, Mary and Joseph find Jesus in the temple of Jerusalem.",
                "I imagine the fear they felt when they realized Jesus was not with the caravan. I imagine their increasing anxiety as three days passed without finding him. I imagine their releif when at last they find him in his ***\"Father’s house\"***.",
                "When we search for Jesus, we too can always find him in his ***\"Father’s house\"***. He will always be there waiting for us."
            ],
            prayer: "I pray that I will find reasons to visit and speak to Jesus regularly."
        )
    ]

    // MARK: Sorrowful

    static let sorrowful: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Agony in the Garden",
            virtue: "Conformity to God’s Will",
            body: [
                "Jesus knows every blow, every wound, and the agony of the cross that lies ahead. Overwhelmed with sorrow, He prays that the cup might pass from Him, yet with perfect love He accepts the Father's will. In that lonely garden, He willingly takes upon Himself the burden of our sins, preparing to give His life so that we might be saved.",
                "I imagine Jesus kneeling in the silence of the garden, choosing obedience over fear and love over escape. That same courage is offered to us through prayer. God is always with us. As He sent an angel to strengthen His Son, He sends us His grace, giving us the strength to carry our crosses with hope and trust.",
            ],
            prayer: "I pray for the courage to conform to God’s will especially when it may be difficult."
        ),
        Mystery(
            number: "Second",
            title: "The Scourging at the Pillar",
            virtue: "Mortification of Sins",
            body: [
                "Jesus is mercilessly whipped. A torture meant to leave Him barely alive. Though He is without sin, He willingly endures every wound for our salvation. With each lash, His precious blood is poured out for the world. Standing nearby, Mary watches the Son she cradled as an infant suffer beyond words, powerless to stop the violence but unwavering in her love.",
                "I imagine the unbearable pain of His flesh. I imagine His immeasurable love for us.",
                "I imagine the sorrow Mary felt as she watched her precious Son suffer. Fighting every mother's instinct to rush to His side and protect Him, yet she remained steadfast, trusting in God's plan even as her heart was breaking."
            ],
            prayer: "I pray for forgiveness for my sins, the sins that contributed to the torture of my Lord."
        ),
        Mystery(
            number: "Third",
            title: "The Crowning with Thorns",
            virtue: "Moral Courage",
            body: [
                "Jesus is stripped, clothed in a scarlet robe, and crowned with piercing thorns. Soldiers mock Him, spit upon Him, and cruelly bow before the King they do not recognize. The crowd demands His crucifixion, though He has done no wrong. Jesus remains silent, not out of weakness, but out of perfect love.",
                "He endures every insult and every wound, choosing mercy over vengeance so that we might know the depths of God's love.",
                "I imagine the heartbreak Jesus experienced as the very people He came to redeem mocked, rejected, and condemned Him. He saw beyond their hatred to their wounded hearts, and even in that moment, His love for them remained steadfast."
            ],
            prayer: "I pray for courage to defend God’s truth and the strength to withstand the criticism and hatred of others."
        ),
        Mystery(
            number: "Fourth",
            title: "The Carrying of the Cross",
            virtue: "Patience",
            body: [
                "Bruised, bloodied, and weakened from His torture, Jesus shoulders the cross that will become the instrument of His death. Every painful step is met with ridicule, scorn, and rejection from the very people He came to save. Though His body falters beneath the cross's crushing weight, His love never does. He continues forward, carrying not only the cross, but the burden of our salvation.",
                "I imagine the crushing weight upon His shoulders; the rough wood rubbing against His open wounds left by the scourging. I imagine His body trembling with exhaustion and pain. Every step is an act of unimaginable love, as He willingly continues toward Calvary for our salvation.",
                "I imagine the silent exchange between Jesus and Mary as they looked upon one another. No words could ease her grief or lessen His pain. Yet together they entrusted themselves to the Father's will. Jesus patiently embraced His suffering so that we might receive the gift of eternal life."
            ],
            prayer: "I pray for the patience to see God's will in my own times of difficulty."
        ),
        Mystery(
            number: "Fifth",
            title: "The Crucifixion",
            virtue: "Salvation",
            body: [
                "Jesus reaches Calvary and is nailed to the cross. Suspended between heaven and earth, He endures the agony of a slow and painful death, offering His life for the salvation of the world. At the foot of the cross stand those who love Him most, His mother Mary, Mary Magdalene, Mary (the wife of Clopas), and His beloved apostle John. Though her heart is pierced with unimaginable sorrow, Mary does not turn away. She remains beside her Son until His final breath, a quiet witness to unwavering faith, steadfast love, and extraordinary courage.",
                "I imagine his mother's heartache. In his words to Mary, ***\"Woman, behold, your son***\" all of us are entrusted to her love."
            ],
            prayer: "I pray in thanksgiving for Christ’s suffering and sacrifice so that I may know eternal rest."
        )
    ]

    // MARK: Luminous

    static let luminous: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Baptism of Jesus",
            virtue: "Openness to the Holy Spirit",
            body: [
                "Though Jesus is without original sin, John baptizes him and God says, ***\"This is my beloved Son, with whom I am well-pleased.\"***",
                "I imagine standing in that cool river, feeling the water rush past me. The sounds of the crowd are muffled as my head goes below the surface. I imagine hearing God’s great voice proclaiming he is pleased with his son."
            ],
            prayer: "I desire God to be pleased with me too, and pray that I can accept the movement of the Holy Spirit in my life."
        ),
        Mystery(
            number: "Second",
            title: "The Wedding at Cana",
            virtue: "Jesus Through Mary",
            body: [
                "It is here Jesus’ public life is put into motion. I imagine Mary noticing that the wine is running out and hearing her ask Jesus for help, confident in his assistance. Because of his great love for Mary, he performs his first miracle at her request. Her command, *\"Do whatever he tells you\"* is for us too. The wine stewards listen and water is turned into wine. When we pray the Rosary she intercedes with her Son on our behalf."
            ],
            prayer: "I pray to grow closer to Jesus with Mary’s help."
        ),
        Mystery(
            number: "Third",
            title: "The Proclamation of the Kingdom",
            virtue: "Repentance",
            body: [
                "Jesus went about the land preaching ***\"the kingdom of God is at hand\"***. He healed the sick and cast out demons.",
                "I imagine the awe of the people watching Jesus proclaim the importance of repenting of our sins as he healed people of their paralysis or leprosy. He preached about love and forgiveness.",
                "We too need healing and repentance."
            ],
            prayer: "I pray for the ability to be humbly and genuinely sorry for my sins against others and against the God who loves me and made me."
        ),
        Mystery(
            number: "Fourth",
            title: "The Transfiguration",
            virtue: "Desire for Holiness",
            body: [
                "Peter, James and John accompany Jesus up Mount Tabor where Jesus is transformed before them in glorious light and Moses and Elijah appear. Peter desires to build tents for them so they may stay. God again proclaims pleasure in Jesus, his beloved Son and tells them to listen to Him.",
                "I imagine the disciples seeing Jesus with the prophets of the past and hearing God’s voice. They received a beautiful gift from God and comforting words from Jesus to not be afraid."
            ],
            prayer: "I pray for the desire to spend time with Christ thinking about his message and striving for holiness."
        ),
        Mystery(
            number: "Fifth",
            title: "The Institution of the Eucharist",
            virtue: "Eucharistic Adoration",
            body: [
                "Jesus gives us the greatest of gifts in his presence in the Eucharist, his body, blood, soul and divinity.",
                "I imagine the disciples hearing these words of the New Covenant and the directive to do this in his remembrance. We reflect on this at every Mass.",
                "We are also invited to visit Jesus in adoration. It takes great faith to believe in the Real Presence."
            ],
            prayer: "I pray for the grace to have that faith, to seek him in adoration and surrender myself humbly to his service."
        )
    ]

    // MARK: Advent

    static let advent: [Mystery] = [
        Mystery(
            number: "First",
            title: "Israel’s hope for a Messiah",
            virtue: "Patience",
            body: [
                "The prophet Isaiah foretells the coming of the Messiah, saying, *\"For a child is born to us, a son is given to us.\"* He will be called Wonder-Counselor, God-Hero, Father-Forever, Prince of Peace, and his kingdom will have no end. Long before Christ’s birth, God promises that a Savior will come to bring peace and salvation to his people.",
                "I imagine hearing these words and waiting with hope for the one God has promised. I imagine the quiet wonder of heaven entering the world not with power or earthly glory, but through the birth of a small and helpless child. No armies arrive. No throne is prepared. Instead, God comes in humility and peace. I imagine the stillness of that holy moment and the joy of knowing that God himself has come to dwell among us."
            ],
            prayer: "I pray for trust in God’s plan, patience as his will unfolds, and peace in knowing that Christ comes to us with humility and love."
        ),
        Mystery(
            number: "Second",
            title: "The Annunciation",
            virtue: "Humility",
            body: [
                "Mary said *yes*. God was asking a great amount of her. She could face disapproval. Joseph could abandon her. She might not be believed. Mary risked a lot because she had faith in God’s goodness.",
                "I imagine her kneeling in wonderment at the angel Gabriel, his hands encompassing hers, his forehead pressed against hers as he tells her of God’s great plan. She whispers *\"Yes\"* knowing that her life is forever changed and possibly going to be much harder. She allows God’s will to be done and with that fiat the salvation of the world is set in motion.",            ],
            prayer: "I pray that I can put God’s will before my own."
        ),
        Mystery(
            number: "Third",
            title: "The Annunciation to Zechariah",
            virtue: "Faith overcomes Doubt",
            body: [
                "The angel Gabriel appears to Zechariah while he is serving in the Temple and tells him that Elizabeth will bear a son named John. This child will be filled with the Holy Spirit and will prepare the way for the coming of the Lord. But Zechariah struggles to believe the angel’s message because he and Elizabeth are advanced in years. Because of his doubt, Gabriel tells him he will be unable to speak until God’s promise is fulfilled.",
                "I imagine the silence and awe inside the Temple as Zechariah stands before the angel. I imagine his confusion and disbelief, but also the wonder of realizing that God is speaking once again after so many years of silence. God has not forgotten his people. Even when nothing seems to be happening, he is preparing the fulfillment of his promises."
            ],
            prayer: "I pray that I may trust in God’s promises despite my own limitations and wait patiently for his plan to unfold in my life."
        ),
        Mystery(
            number: "Fourth",
            title: "The Annunciation to Saint Joseph",
            virtue: "Faith",
            body: [
                "Mary, who is engaged to Joseph, is found to be pregnant through the Holy Spirit before they live together as husband and wife. Joseph is a righteous and compassionate man. Though hurt and confused, he does not want to shame Mary publicly, so he decides to quietly end the engagement.",
                "An angel appears and tells him, *\"Behold, the virgin shall conceive and bear a son, and they shall name him Emmanuel, which means God is with us.\"*",
                "Morning comes. I imagine him going to Mary not with anger, but with peace. Quiet courage fills his actions. No grand speeches. No demand for recognition. Just simple obedience to the Will of God."
            ],
            prayer: "I pray that I may have faith in God's plan over my own, I may have the grace to have unwavering obedience, righteousness, and quiet faith in the face of confusion.",
        ),
        Mystery(
            number: "Fifth",
            title: "The Birth of Saint John the Baptist ",
            virtue: "Joy from Hopelessness",
            body: [
                "When Elizabeth gives birth to her son, her neighbors and relatives rejoice with her because they see the mercy God has shown. Everyone assumes the child will be named after his father, Zechariah, but Elizabeth says, *\"No. He will be called John.\"* When they question Zechariah, he writes on a tablet, *\"John is his name.\"* At that moment his speech returns, and he immediately begins praising God.",
                "I imagine the joy and amazement of everyone gathered there as Zechariah suddenly speaks after months of silence. I imagine Elizabeth holding her child with gratitude after so many years of waiting and disappointment. This child is part of something much greater than anyone can yet understand. God is preparing the way for the coming of Christ and fulfilling the promises he has made to his people."
            ],
            prayer: "I pray that I may trust in God’s promises."
        )
    ]

    // MARK: Christmas

    static let christmas: [Mystery] = [
        Mystery(
            number: "First",
            title: "Annunciation of Jesus birth to shepherds",
            virtue: "Humility",
            body: [
                "Shepherds are watching over their flocks in the fields at night when an angel of the Lord suddenly appears before them. The glory of God shines around them and they are filled with fear. The angel tells them not to be afraid because he brings good news of great joy for all people. In the city of David, a Savior has been born, Christ the Lord.",
                "Suddenly the sky is filled with a multitude of angels praising God and proclaiming, *\"Glory to God in the highest and on earth peace to those on whom his favor rests.\"* After finding Mary, Joseph, and the infant Jesus, the shepherds return glorifying and praising God for all they have seen and heard.",
                "I imagine the stillness of the night suddenly overcome by heavenly light and song. I imagine the shepherds trembling in fear and wonder as the angels appear before them. Though they are humble and ordinary men, God chooses them to first hear the news of Christ’s birth. I imagine their joy as they kneel before the newborn Savior and their amazement as they return praising God.",
            ],
            prayer: "I pray that I may place God’s will before my own and respond with trust and praise when he calls me to follow him."
        ),
        Mystery(
            number: "Second",
            title: "Joseph and Mary named their newborn Jesus",
            virtue: "Obedience",
            body: [
                "Eight days after his birth, Jesus is circumcised according to the law and is given the name announced by the angel before he was conceived in Mary’s womb. Mary and Joseph faithfully follow God’s command, trusting in the mission and purpose already prepared for their son.",
                "I imagine Mary and Joseph looking upon the infant Jesus with love and wonder as they speak his holy name for the first time. I imagine the quiet moments of those early days as they cared for him while still not fully understanding all that God’s plan would require. Yet they continue forward with trust and obedience."
            ],
            prayer: "I pray for trust in God’s plan and patience in waiting for it to unfold."
        ),
        Mystery(
            number: "Third",
            title: "Adoration of the Magi",
            virtue: "Wisdom",
            body: [
                "When Jesus is born in Bethlehem, wise men from the east follow a star to Jerusalem seeking the newborn King of the Jews. Guided by the light God has given them, they journey far to find and worship the Christ child. When they arrive in Jerusalem,they find Jesus with Mary and Joseph. They kneel before him in homage and offer gifts of gold, frankincense, and myrrh. After being warned in a dream not to return to Herod, they depart for their homeland by another way.",
                "I imagine the long journey of the Magi as they faithfully follow the star through uncertainty and distance. I imagine their wonder and joy when they finally see the child Jesus and kneel before him in worship. Though they are men of wisdom and importance, they humble themselves before a small child because they recognize the presence of God. I imagine Mary quietly watching as these travelers honor her son with precious gifts."
            ],
            prayer: "I pray that I may faithfully seek Christ as the Magi did and have the wisdom and courage to follow where God leads me."
        ),
        Mystery(
            number: "Fourth",
            title: "Holy Innocents",
            virtue: "Defense of the Vulnerable",
            body: [
                "When Herod realizes that the Magi have not returned to him, he becomes filled with anger and orders the death of all the young boys in Bethlehem and the surrounding area who are two years old and younger. In this great sorrow, the words of the prophet Jeremiah are fulfilled: *\"A voice was heard in Ramah, sobbing and loud lamentation; Rachel weeping for her children, and she would not be consoled, since they were no more.\"*",
                "Though they are only small children and cannot yet speak his name, the Holy Innocents bear witness to Christ through their suffering and death. They become the first martyrs, innocent lives lost because of the fear and evil in the heart of Herod.",
                "I imagine the grief and cries of the mothers and fathers as their children are taken from them. I imagine the fear that spread through Bethlehem and the sorrow carried by those families for the rest of their lives. Even at the beginning of Christ’s earthly life, suffering and evil are present in the world he has come to save."
            ],
            prayer: "I pray that I may remember the cost of sin and evil, protect the vulnerable and innocent, and trust that Christ remains present even in times of sorrow and suffering."
        ),
        Mystery(
            number: "Fifth",
            title: "Flight into Egypt",
            virtue: "Courage",
            body: [
                "After the Magi depart, an angel appears to Joseph in a dream and warns him to take Mary and Jesus and flee to Egypt because Herod seeks to destroy the child. In the middle of the night, Joseph rises without hesitation and leads his family away to safety. They remain in Egypt until Herod’s death, fulfilling the words spoken by the prophet, *\"Out of Egypt I called my son.\"*",
                "I imagine Joseph waking suddenly from sleep and immediately understanding the danger surrounding Jesus and Mary. I imagine the hurried preparations in the darkness as he gathers what little they have before beginning the long journey to Egypt. Though uncertain of what lies ahead, Joseph does not delay in obeying God’s command. I imagine Mary trusting Joseph as he leads and protects their family through fear and uncertainty."
            ],
            prayer: "I pray that St. Joseph will protect us as he protected Jesus and that I may trust God with courage and obedience when he calls me to act."
        )
    ]

    // MARK: St. Joseph

    static let stJoseph: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Annunciation to Saint Joseph",
            virtue: "Faith",
            body: [
                "Mary, who is engaged to Joseph, is found to be pregnant through the Holy Spirit before they live together as husband and wife. Joseph is a righteous and compassionate man. Though hurt and confused, he does not want to shame Mary publicly, so he decides to quietly end the engagement.",
                "An angel appears and tells him, *\"Behold, the virgin shall conceive and bear a son, and they shall name him Emmanuel, which means God is with us.\"*",
                "Morning comes. I imagine him going to Mary not with anger, but with peace. Quiet courage fills his actions. No grand speeches. No demand for recognition. Just simple obedience to the Will of God."
            ],
            prayer: "I pray that I may have faith in God's plan over my own, I may have the grace to have unwavering obedience, righteousness, and quiet faith in the face of confusion.",
        ),
        Mystery(
            number: "Second",
            title: "The Birth of Our Lord",
            virtue: "Poverty of Spirit / Detachment from Material Things",
            body: [
                "Mary and Joseph are far from home and she is about to give birth. They find nowhere to stay. Rather than panicking, they rely on God who leads them to a safe, warm place for his son’s birth.",
                "I imagine their worry but also their sense of calm. They know God cares for them and he will not abandon them on this holy journey. As the angels announce Jesus’ birth and the shepherds come to pay him homage, Mary and Joseph are surrounded by God’s love."
            ],
            prayer: "I pray for the grace to depend on God completely."
        ),
        Mystery(
            number: "Third",
            title: "Flight into Egypt",
            virtue: "Courage",
            body: [
                "After the Magi depart, an angel appears to Joseph in a dream and warns him to take Mary and Jesus and flee to Egypt because Herod seeks to destroy the child. In the middle of the night, Joseph rises without hesitation and leads his family away to safety. They remain in Egypt until Herod’s death, fulfilling the words spoken by the prophet, *\"Out of Egypt I called my son.\"*",
                "I imagine Joseph waking suddenly from sleep and immediately understanding the danger surrounding Jesus and Mary. I imagine the hurried preparations in the darkness as he gathers what little they have before beginning the long journey to Egypt. Though uncertain of what lies ahead, Joseph does not delay in obeying God’s command. I imagine Mary trusting Joseph as he leads and protects their family through fear and uncertainty."
            ],
            prayer: "I pray that St. Joseph will protect us as he protected Jesus and that I may trust God with courage and obedience when he calls me to act."
        ),
        Mystery(
            number: "Fourth",
            title: "St. Joseph watches Jesus grow into manhood.",
            virtue: "Diligence and Perseverance",
            body: [
                "After finding Jesus in the Temple, Mary and Joseph return with him to Nazareth, where he lives in obedience to them. Mary keeps all these things in her heart as Jesus grows in wisdom, age, and favor before God and man.",
                "I imagine the quiet years in Nazareth as Mary and Joseph raise Jesus in their home. I imagine the ordinary moments they share together through work, prayer, and daily life. Though Jesus is the Son of God, he humbly obeys his parents and grows within their care and guidance. I imagine Mary and Joseph reflecting silently on all that God is doing through their son even when much remains hidden from their understanding."
            ],
            prayer: "I may guide myself and my famly to live a holy and faithful life and help us grow in wisdom, love, and closeness to God."
        ),
        Mystery(
            number: "Fifth",
            title: "The Death of St. Joseph",
            virtue: "Grace of a Happy Death",
            body: [
                "Joseph has grown old after many years of quiet work and faithful service to God. His hands are worn from labor and age, yet Jesus remains beside him. Mary watches with both sorrow and peace as the earthly life of Joseph comes to its end.",
                "I imagine the stillness of that room filled not with fear, but with love and trust in God. I imagine Joseph looking upon Jesus, the child he protected and raised. After years of humble obedience and hidden sacrifice, Joseph rests peacefully in the presence of Jesus and Mary. He never preached to crowds, performed miracles, or sought recognition, yet his faithful and quiet life pleased God greatly. I imagine Jesus holding Joseph close as he entrusts his soul to the Father."
            ],
            prayer: "I pray for the grace of a holy and peaceful death surrounded by those I love and strengthened by faith in God’s mercy."
        )
    ]

// MARK: Adoration

static let adoration: [Mystery] = [
    Mystery(
        number: "First",
        title: "Passover",
        virtue: "Trust",
        body: [
            "God sends Moses to lead the Israelites out of Egyptian bondage and into the promised land. Moses tells the people to sacrifice an unblemished lamb and place its blood upon their doorposts so that the Lord will pass over their homes.",
            "I imagine the fear and hope the Israelites must have felt that night as they trusted in God’s command and marked their homes with the blood of the lamb. I imagine families gathered together waiting for deliverance and praying for protection. Just as the blood of the lamb saved them from physical death, Jesus, the true Lamb of God, saves us from eternal death through his sacrifice."
        ],
        prayer: "I pray for the faith to trust in God’s protection even in times of fear and uncertainty.",
    ),
    Mystery(
        number: "Second",
        title: "Establishment of the Eucharist",
        virtue: "True Belief in the Real Presence",
        body: [
            "Jesus gives us the greatest of gifts in his presence in the Eucharist, his body, blood, soul and divinity. I imagine the disciples hearing these words of the New Covenant and the directive to do this in his remembrance. We reflect on this at every Mass. We are also invited to visit Jesus in adoration. It takes great faith to believe in the Real Presence."
        ],
        prayer: "I pray for the grace to have that faith, to seek him in adoration and surrender myself humbly to his service."
    ),
    Mystery(
        number: "Third",
        title: "Eternal Life",
        virtue: "Faith",
        body: [
            "Jesus tells his disciples that ***\"Whoever eats my flesh and drinks my blood will have eternal life.\"*** He offers himself completely so that we may remain united with him and share in everlasting life.",
            "I imagine the disciples listening in confusion and wonder as Jesus speaks these difficult words. Some may have questioned how this could be possible while others trusted even without fully understanding.",
            "I imagine the great gift Jesus gives us in the Eucharist, offering his body and blood so that we may be spiritually nourished and drawn closer to him."
        ],
        prayer: "I pray for the grace of eternal life with him in heaven."
    ),
    Mystery(
        number: "Fourth",
        title: "The Bread of Life",
        virtue: "Spiritual Nourishment",
        body: [
            "Jesus tells his disciples to, ***\"not to work for food that perishes but for the food that endures for eternal life.\"*** The crowd asks for signs so that they may believe, remembering how their ancestors were fed with manna in the wilderness. Jesus tells them that it is his Father who gives the true bread from heaven and then reveals to them, ***\"I am the bread of life; whoever comes to me will never hunger, and whoever believes in me will never thirst.\"***",
            
            "I imagine the disciples confusion as he speaks not of earthly bread but of something greater that can satisfy the soul forever. I imagine the disciples listening closely, trying to understand this mystery of the bread of life. Jesus reminds them, and us, that only he can truly fulfill the deepest hunger of the human heart."
        ],
        prayer: "I pray in thanksgiving that the Bread of Life will nourish my soul."
    ),
    Mystery(
        number: "Fifth",
        title: "The Road to Emmaus",
        virtue: "Spiritual Nourishment",
        body: [
            "On the road to Emmaus, two disciples walk together after the death of Jesus, filled with sadness and confusion over all that had happened in Jerusalem. Jesus comes alongside them, though they do not recognize him, and he explains how the scriptures foretold the suffering and resurrection of the Messiah. When they arrive at their destination, they invite him to stay with them. As he blesses and breaks the bread, their eyes are opened and they recognize him before he vanishes from their sight.",
            "I imagine the disappointment and grief the disciples carried as they walked along the road wondering if all their hope had been lost. I imagine Jesus listening patiently to their fears and gently helping them understand God’s plan. I imagine the comfort they felt as their hearts began to burn within them while he spoke. Then, in the breaking of the bread, they finally recognize him. I imagine their amazement and joy in realizing that Jesus had been walking beside them the entire time. Like the disciples on the road to Emmaus, we do not always recognize Jesus near us in difficult moments, yet he continues to guide and nourish us through his presence in the Eucharist."
        ],
        prayer: " I pray to recognize Christ walking beside me each day and for a heart open to his presence."
    ),
]
}


// MARK: - St. Joseph Closing Prayer

let stjosephPrayer: String = """
To you, O Blessed Joseph, we come in our trials, and having asked the help of your most holy spouse, we confidently ask your patronage also. Through that sacred bond of charity which united you to the Immaculate Virgin Mother of God and through the fatherly love with which you embraced the Child Jesus, we humbly beg you to look graciously upon the beloved inheritance which Jesus Christ purchased by his blood, and to aid us in our necessities with your power and strength.

O most provident guardian of the Holy Family, defend the chosen children of Jesus Christ. Most beloved father, dispel the evil of falsehood and sin. Our most mighty protector, graciously assist us from heaven in our struggle with the powers of darkness. And just as you once saved the Child Jesus from mortal danger, so now defend God’s Holy Church from the snares of her enemies and from all adversity. Shield each one of us by your constant protection, so that, supported by your example and your help, we may be able to live a virtuous life, to die a holy death, and to obtain eternal happiness in heaven.
"""

// MARK: - Color Extensions

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let rosaryBg        = Color(red: 0.102, green: 0.102, blue: 0.102)
    static let rosaryElevated  = Color(red: 0.165, green: 0.165, blue: 0.165)
    static let rosaryCard      = Color(red: 0.145, green: 0.145, blue: 0.145)
    static let rosaryText      = Color(red: 0.925, green: 0.925, blue: 0.925)
    static let rosarySecondary = Color(red: 0.776, green: 0.776, blue: 0.776)
    static let rosaryMuted     = Color(red: 0.420, green: 0.420, blue: 0.420)
}
