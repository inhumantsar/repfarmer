local _, R = ...

R.writs, R.crates, R.names = {}, {}, {}
R.tiers = {
    [10] = { name = "Journeyman", color = "|cff1eff00", rep = 175, maxCoin = 10000, sealed = 262888 },
    [20] = { name = "Expert", color = "|cff0070dd", rep = 225, maxCoin = 25000, sealed = 262889 },
    [35] = { name = "Artisan", color = "|cffa335ee", rep = 300, maxCoin = 60000, sealed = 262890 },
}

function R.WritTitle(tier, name)
    return tier.color .. name .. "|r"
end

-- Forever UI map IDs for the zone-relative turn-in coordinates.
local maps = {
    ["Alterac Mountains"] = 1416,
    ["Arathi Highlands"] = 1417,
    ["Ashenvale"] = 1440,
    ["Azshara"] = 1447,
    ["Badlands"] = 1418,
    ["Blasted Lands"] = 1419,
    ["Burning Steppes"] = 1428,
    ["Deadwind Pass"] = 1430,
    ["Desolace"] = 1443,
    ["Duskwood"] = 1431,
    ["Dustwallow Marsh"] = 1445,
    ["Eastern Plaguelands"] = 1423,
    ["Felwood"] = 1448,
    ["Feralas"] = 1444,
    ["Hillsbrad Foothills"] = 1424,
    ["Moonglade"] = 1450,
    ["Mount Hyjal"] = 2482,
    ["Riverglades"] = 2548,
    ["Searing Gorge"] = 1427,
    ["Silithus"] = 1451,
    ["Stonetalon Mountains"] = 1442,
    ["Stranglethorn Vale"] = 1434,
    ["Swamp of Sorrows"] = 1435,
    ["Tanaris"] = 1446,
    ["The Hinterlands"] = 1425,
    ["Thousand Needles"] = 1441,
    ["Un'Goro Crater"] = 1449,
    ["Western Plaguelands"] = 1422,
    ["Wetlands"] = 1437,
    ["Winterspring"] = 1452,
}

-- Quest ID, order item, required item, name, level, destination and quantity.
local function writ(quest, id, item, name, level, zone, customer, x, y, count)
    R.names[id] = "Craftsman's Writ: " .. name
    R.names[item] = name
    table.insert(R.writs, {
        quest = quest, id = id, item = item, name = name, level = level,
        zone = zone, mapID = maps[zone], customer = customer, x = x, y = y, count = count or 1,
    })
end

writ(94004, 264011, 3391, "Elixir of Ogre's Strength", 10, "Alterac Mountains", "Sos'mol", 38.4, 61.13)
writ(94212, 264012, 3383, "Elixir of Wisdom", 10, "Arathi Highlands", "Muggol Breezebeard", 48.68, 55.78)
writ(94213, 264013, 3385, "Lesser Mana Potion", 10, "Ashenvale", "Ash'alari", 60.24, 72.66)
writ(94214, 264014, 6048, "Shadow Protection Potion", 10, "Duskwood", "Kzixx", 81.82, 19.77)
writ(94215, 264015, 5634, "Free Action Potion", 10, "Hillsbrad Foothills", "Webbed Mudsnout Gnoll", 62.4, 69.23)
writ(94216, 264016, 3390, "Elixir of Lesser Agility", 10, "Stonetalon Mountains", "Ziz Fizziks", 58.99, 62.6)
writ(94217, 264017, 3388, "Lesser Troll's Blood Elixir", 10, "Stranglethorn Vale", "Short John Mithril", 29.59, 47.38)
writ(94218, 264018, 8951, "Elixir of Defense", 10, "Thousand Needles", "Rizzle Brassbolts", 77.22, 77.4)
writ(94219, 264019, 5996, "Draught of Water Breathing", 10, "Wetlands", "Kixxle", 50.2, 37.74)
writ(94220, 264020, 5540, "Pearl-Handled Dagger", 10, "Alterac Mountains", "Alan Sneeks", 30.62, 61.02)
writ(94221, 264021, 11128, "Golden Rod", 10, "Arathi Highlands", "Muggol Breezebeard", 48.68, 55.78)
writ(94222, 264022, 5541, "Iridescent Hammer", 10, "Ashenvale", "Cowardly Peon", 78.47, 68.89)
writ(94223, 264023, 15869, "Silver Skeleton Key", 10, "Duskwood", "Battered Trunk", 26.27, 36.19)
writ(94224, 264024, 3491, "Heavy Bronze Mace", 10, "Hillsbrad Foothills", "Gorgrash", 80.02, 48.47)
writ(94225, 264025, 2865, "Rough Bronze Leggings", 10, "Stonetalon Mountains", "Ziz Fizziks", 58.99, 62.6)
writ(94226, 264026, 3485, "Green Iron Gauntlets", 10, "Stranglethorn Vale", "\"Sea Wolf\" MacKinley", 27.78, 77.07)
writ(94227, 264027, 3848, "Big Bronze Knife", 10, "Thousand Needles", "\"Plucky\" Johnson", 79.61, 75.63)
writ(94228, 264028, 3484, "Green Iron Boots", 10, "Wetlands", "Kixxle", 50.2, 37.74)
writ(94229, 264029, 5507, "Ornate Spyglass", 10, "Alterac Mountains", "Alan Sneeks", 30.62, 61.02)
writ(94230, 264030, 4384, "Explosive Sheep", 10, "Arathi Highlands", "Alyce", 33.98, 23.32)
writ(94231, 264031, 4383, "Moonsight Rifle", 10, "Ashenvale", "Grembly", 82.13, 50.99)
writ(94232, 264032, 4381, "Minor Recombobulator", 10, "Duskwood", "Kzixx", 81.82, 19.77)
writ(94233, 264033, 6712, "Practice Lock", 10, "Hillsbrad Foothills", "Gorgrash", 80.02, 48.47)
writ(94234, 264034, 4373, "Shadow Goggles", 10, "Stonetalon Mountains", "Ziz Fizziks", 58.99, 62.6)
writ(94235, 264035, 7506, "Gnomish Universal Remote", 10, "Stranglethorn Vale", "Scooty", 27.6, 77.48)
writ(94236, 264036, 4380, "Big Bronze Bomb", 10, "Thousand Needles", "Razzeric", 80.33, 76.09)
writ(94237, 264037, 8069, "Crafted Solid Shot", 10, "Wetlands", "Kixxle", 50.2, 37.74, 200)
writ(94238, 264038, 18662, "Heavy Leather Ball", 10, "Alterac Mountains", "Sos'mol", 38.4, 61.13)
writ(94239, 264039, 5958, "Fine Leather Pants", 10, "Arathi Highlands", "Alyce", 33.98, 23.32)
writ(94240, 264040, 7349, "Herbalist's Gloves", 10, "Ashenvale", "Murache", 64.77, 80.15)
writ(94241, 264041, 2317, "Dark Leather Tunic", 10, "Duskwood", "Kzixx", 81.82, 19.77)
writ(94242, 264042, 7358, "Pilferer's Gloves", 10, "Hillsbrad Foothills", "Kris Legace", 80.14, 38.89)
writ(94243, 264043, 7371, "Heavy Quiver", 10, "Stonetalon Mountains", "Ziz Fizziks", 58.99, 62.6)
writ(94244, 264044, 4252, "Dark Leather Shoulders", 10, "Stranglethorn Vale", "Narkk", 28.13, 74.42)
writ(94245, 264045, 4254, "Barbaric Gloves", 10, "Thousand Needles", "Goblin Pit Boss", 79.9, 76.74)
writ(94246, 264046, 7284, "Red Whelp Gloves", 10, "Wetlands", "Kixxle", 50.2, 37.74)
writ(94247, 264047, 5766, "Lesser Wizard's Robe", 10, "Alterac Mountains", "Alan Sneeks", 30.62, 61.02)
writ(94248, 264048, 6263, "Blue Overalls", 10, "Arathi Highlands", "Alyce", 33.98, 23.32)
writ(94249, 264049, 7048, "Azure Silk Hood", 10, "Ashenvale", "Cowardly Peon", 78.47, 68.89)
writ(94250, 264050, 4245, "Small Silk Pack", 10, "Duskwood", "Kzixx", 81.82, 19.77)
writ(94251, 264051, 4317, "Phoenix Pants", 10, "Alterac Mountains", "Bath'rah the Windwatcher", 80.5, 66.92)
writ(94252, 264052, 4313, "Red Woolen Boots", 10, "Stonetalon Mountains", "Ziz Fizziks", 58.99, 62.6)
writ(94253, 264053, 10048, "Colorful Kilt", 10, "Stranglethorn Vale", "Hekshi", 50.66, 19.26)
writ(94254, 264054, 6264, "Greater Adept's Robe", 10, "Thousand Needles", "Magus Tirth", 78.29, 75.7)
writ(94255, 264055, 4321, "Spider Silk Slippers", 10, "Wetlands", "Kixxle", 50.2, 37.74)

writ(94256, 264056, 6050, "Frost Protection Potion", 20, "Badlands", "Lotwil Veriatus", 25.95, 44.87)
writ(94257, 264057, 3823, "Lesser Invisibility Potion", 20, "Desolace", "Centaur Pariah", 50.42, 86.65)
writ(94258, 264058, 4623, "Lesser Stoneshield Potion", 20, "Dustwallow Marsh", "Mudcrush Durtfeet", 35.15, 38.26)
writ(94259, 264059, 6052, "Nature Protection Potion", 20, "Felwood", "Greta Mosshoof", 51.21, 82.11)
writ(94260, 264060, 10592, "Catseye Draught", 20, "Feralas", "Scout Raroul", 72.41, 52.47)
writ(94261, 264061, 5633, "Great Rage Potion", 20, "Moonglade", "Dendrite Starblaze", 56.21, 30.64)
writ(94262, 264062, 3827, "Mana Potion", 20, "Riverglades", "Spek", 76.91, 54.07)
writ(94263, 264063, 6049, "Fire Protection Potion", 20, "Searing Gorge", "Durganon", 41.06, 58.29)
writ(94264, 264064, 3824, "Shadow Oil", 20, "Swamp of Sorrows", "Mukomonji", 62.39, 52.85)
writ(94265, 264065, 9061, "Goblin Rocket Fuel", 20, "Tanaris", "Alchemist Pestlezugg", 50.89, 26.96)
writ(94266, 264066, 8949, "Elixir of Agility", 20, "The Hinterlands", "Juo", 80.13, 55.39)
writ(94267, 264067, 9144, "Wildvine Potion", 20, "Un'Goro Crater", "Spark Nilminer", 43.5, 7.42)
writ(94268, 264068, 7922, "Steel Plate Helm", 20, "Badlands", "Furious Shadowforge Digger", 44.29, 11.42)
writ(94269, 264069, 9060, "Inlaid Mithril Cylinder", 20, "Desolace", "Bibbly F'utzbuckle", 62.33, 38.99)
writ(94270, 264070, 6041, "Steel Weapon Chain", 20, "Dustwallow Marsh", "Ugbert", 40.99, 27.88)
writ(94271, 264071, 7928, "Ornate Mithril Shoulders", 20, "Felwood", "Taronn Redfeather", 50.89, 81.62)
writ(94272, 264072, 7942, "Blue Glittering Axe", 20, "Feralas", "Scout Raroul", 72.41, 52.47)
writ(94273, 264073, 3853, "Moonsteel Broadsword", 20, "Moonglade", "Meliri", 51.18, 42.31)
writ(94274, 264074, 3837, "Golden Scale Coif", 20, "Riverglades", "Spek", 76.91, 54.07)
writ(94275, 264075, 7964, "Solid Sharpening Stone", 20, "Searing Gorge", "Master Smith Burninate", 38.8, 28.51)
writ(94276, 264076, 7943, "Wicked Mithril Blade", 20, "Swamp of Sorrows", "Mukomonji", 62.39, 52.85)
writ(94277, 264077, 11144, "Truesilver Rod", 20, "Tanaris", "Spigot Operator Luglunket", 52.49, 28.45)
writ(94278, 264078, 9366, "Golden Scale Gauntlets", 20, "The Hinterlands", "Gilveradin Sunchaser", 26.71, 48.59)
writ(94279, 264079, 7941, "Heavy Mithril Axe", 20, "Un'Goro Crater", "Torwa Pathfinder", 71.64, 75.96)
writ(94280, 264080, 4396, "Mechanical Dragonling", 20, "Badlands", "Garyanne Fleezlebop", 67.69, 51.7)
writ(94281, 264081, 4392, "Advanced Target Dummy", 20, "Desolace", "Bibbly F'utzbuckle", 62.33, 38.99)
writ(94282, 264082, 4393, "Craftsman's Monocle", 20, "Dustwallow Marsh", "The Ravenous", 54, 56.48)
writ(94283, 264083, 4395, "Goblin Land Mine", 20, "Felwood", "Jessir Moonbow", 51.35, 82.01)
writ(94284, 264084, 10501, "Catseye Ultra Goggles", 20, "Feralas", "Scout Raroul", 72.41, 52.47)
writ(94285, 264085, 10560, "Unstable Trigger", 20, "Moonglade", "Narianna", 53.34, 42.7)
writ(94286, 264086, 4852, "Flash Bomb", 20, "Riverglades", "Spek", 76.91, 54.07)
writ(94287, 264087, 10500, "Fire Goggles", 20, "Searing Gorge", "Durganon", 41.06, 58.29)
writ(94288, 264088, 10514, "Mithril Frag Bomb", 20, "Swamp of Sorrows", "Bullets Bigblast", 69.98, 41.6)
writ(94289, 264089, 10498, "Gyromatic Micro-Adjuster", 20, "Tanaris", "Jhordy Lapforge", 52.3, 26.89)
writ(94290, 264090, 11590, "Mechanical Repair Kit", 20, "The Hinterlands", "Rhapsody Shindigger", 26.94, 48.59)
writ(94291, 264091, 16005, "Dark Iron Bomb", 20, "Un'Goro Crater", "Gibbert", 44.1, 7.19)
writ(94292, 264092, 8174, "Comfortable Leather Hat", 20, "Badlands", "Garek", 61.94, 54.26)
writ(94293, 264093, 5965, "Guardian Cloak", 20, "Desolace", "Azore Aldamort", 38.88, 27.16)
writ(94294, 264094, 7378, "Dusky Bracers", 20, "Dustwallow Marsh", "The Ravenous", 54, 56.48)
writ(94295, 264095, 8214, "Wild Leather Helmet", 20, "Felwood", "Ivy Leafrunner", 50.96, 81.58)
writ(94296, 264096, 8210, "Wild Leather Shoulders", 20, "Feralas", "Scout Raroul", 72.41, 52.47)
writ(94297, 264097, 8217, "Quickdraw Quiver", 20, "Moonglade", "Narianna", 53.34, 42.7)
writ(94298, 264098, 7391, "Swift Boots", 20, "Riverglades", "Spek", 76.91, 54.07)
writ(94299, 264099, 8192, "Nightscape Shoulders", 20, "Searing Gorge", "Evonice Sootsmoker", 38.35, 27.74)
writ(94300, 264100, 8201, "Big Voodoo Mask", 20, "Swamp of Sorrows", "Mukomonji", 62.39, 52.85)
writ(94301, 264101, 8200, "Big Voodoo Robe", 20, "Tanaris", "Yeh'kinya", 66.99, 22.36)
writ(94302, 264102, 8189, "Turtle Scale Breastplate", 20, "The Hinterlands", "Juo", 80.13, 55.39)
writ(94303, 264103, 8218, "Thick Leather Ammo Pouch", 20, "Un'Goro Crater", "Nergal", 43.27, 7.73)
writ(94304, 264104, 10050, "Mageweave Bag", 20, "Badlands", "Rigglefuzz", 42.39, 52.93)
writ(94305, 264105, 10023, "Shadoweave Gloves", 20, "Desolace", "Willow", 62.2, 39.63)
writ(94306, 264106, 7063, "Crimson Silk Robe", 20, "Dustwallow Marsh", "Tabetha", 46.06, 57.09)
writ(94307, 264107, 10004, "Shadoweave Robe", 20, "Felwood", "Eridan Bluewind", 51.35, 81.51)
writ(94308, 264108, 22246, "Enchanted Mageweave Pouch", 20, "Felwood", "Impsy", 41.36, 45.02)
writ(94309, 264109, 4329, "Star Belt", 20, "Moonglade", "Mylentha Riverbend", 51.77, 32.58)
writ(94310, 264110, 9998, "Black Mageweave Vest", 20, "Riverglades", "Spek", 76.91, 54.07)
writ(94311, 264111, 10009, "Red Mageweave Pants", 20, "Searing Gorge", "Lookout Captain Lolo Longstriker", 37.74, 26.56)
writ(94312, 264112, 10052, "Orange Martial Shirt", 20, "Swamp of Sorrows", "Bullets Bigblast", 69.98, 41.6)
writ(94313, 264113, 10008, "White Bandit Mask", 20, "Tanaris", "Vizzklick", 51.01, 27.36)
writ(94314, 264114, 10042, "Cindercloth Robe", 20, "The Hinterlands", "Atal'ai Exile", 33.75, 75.21)
writ(94315, 264115, 7061, "Earthen Silk Belt", 20, "Un'Goro Crater", "Petra Grossen", 43.7, 7.24)

writ(94316, 264116, 9224, "Potion of Demonslaying", 35, "Azshara", "Archmage Xylem", 29.25, 40.21)
writ(94317, 264117, 12190, "Dreamless Sleep Potion", 35, "Blasted Lands", "Kum'isha the Collector", 51.98, 35.65)
writ(94318, 264118, 13457, "Greater Fire Protection Potion", 35, "Burning Steppes", "Gorzeeki Wildeyes", 12.44, 31.63)
writ(94319, 264119, 9233, "Draught of Detect Demon", 35, "Deadwind Pass", "Hastings", 46.99, 75.32)
writ(94320, 264120, 9088, "Gift of Arthas", 35, "Eastern Plaguelands", "Adon", 50.92, 11.48)
writ(94321, 264121, 13513, "Flask of Chromatic Resistance", 35, "Winterspring", "Earthcaller Franzahl", 53.98, 90.39)
writ(94322, 264122, 3387, "Limited Invulnerability Potion", 35, "Silithus", "Jarund Stoutstrider", 82.05, 18.08)
writ(94323, 264123, 18253, "Major Rejuvenation Potion", 35, "Western Plaguelands", "Kirala Fairgrass", 59.57, 53.15)
writ(94324, 264124, 246948, "Distilled Firewater", 35, "Winterspring", "Bor'dorc", 64.84, 33.22)
writ(94325, 264125, 12417, "Radiant Circlet", 35, "Azshara", "Rayan Dawnrisen", 30.01, 40.18)
writ(94326, 264126, 12416, "Radiant Belt", 35, "Blasted Lands", "Kum'isha the Collector", 51.98, 35.65)
writ(94327, 264127, 7929, "Orcish War Leggings", 35, "Burning Steppes", "Ugkragg", 38.42, 35.44)
writ(94328, 264128, 7969, "Mithril Spurs", 35, "Deadwind Pass", "Calliard", 48.35, 68.72)
writ(94329, 264129, 12422, "Imperial Plate Chest", 35, "Eastern Plaguelands", "Injured Soldier", 62.99, 43.24)
writ(94330, 264130, 20549, "Darkrune Gauntlets", 35, "Winterspring", "Earthcaller Franzahl", 53.98, 90.39)
writ(94331, 264131, 12775, "Huge Thorium Battleaxe", 35, "Silithus", "Cenarion Hold Berserker", 56.45, 36.28)
writ(94332, 264132, 15872, "Arcanite Skeleton Key", 35, "Western Plaguelands", "Suspicious Adventurer", 65.74, 76.1)
writ(94333, 264133, 7947, "Ebon Shiv", 35, "Winterspring", "Xizzer Fizzbolt", 60.8, 38.6)
writ(94334, 264134, 16023, "Masterwork Target Dummy", 35, "Azshara", "Rayan Dawnrisen", 30.01, 40.18)
writ(94335, 264135, 10504, "Green Lens", 35, "Blasted Lands", "Kum'isha the Collector", 51.98, 35.65)
writ(94336, 264136, 15996, "Lifelike Mechanical Toad", 35, "Burning Steppes", "Ugkragg", 38.42, 35.44)
writ(94337, 264137, 18645, "Gnomish Alarm-O-Bot", 35, "Deadwind Pass", "Hastings", 46.99, 75.32)
writ(94338, 264138, 18587, "Goblin Jumper Cables XL", 35, "Eastern Plaguelands", "Caretaker Alen", 69.93, 53.72)
writ(94339, 264139, 18232, "Field Repair Bot 74A", 35, "Mount Hyjal", "Kaylaena Springwhisper", 60.1, 61.18)
writ(94340, 264140, 18631, "Truesilver Transformer", 35, "Silithus", "Khur Hornstriker", 48.67, 37)
writ(94341, 264141, 10548, "Sniper Scope", 35, "Western Plaguelands", "Suspicious Adventurer", 65.74, 76.1)
writ(94342, 264142, 21277, "Tranquil Mechanical Yeti", 35, "Winterspring", "Umi Rumplesnicker", 60.88, 37.62)
writ(94343, 264143, 15087, "Wicked Leather Pants", 35, "Azshara", "Ziv'al", 52.53, 22.05)
writ(94344, 264144, 18258, "Gordok Ogre Suit", 35, "Blasted Lands", "Kum'isha the Collector", 51.98, 35.65)
writ(94345, 264145, 15053, "Volcanic Breastplate", 35, "Burning Steppes", "Scorched Dwarf", 84.37, 26.83)
writ(94346, 264146, 15094, "Runic Leather Headband", 35, "Deadwind Pass", "Hastings", 46.99, 75.32)
writ(94347, 264147, 15084, "Wicked Leather Bracers", 35, "Eastern Plaguelands", "Quartermaster Miranda Breechlock", 71.79, 50.25)
writ(94348, 264148, 15075, "Chimeric Vest", 35, "Winterspring", "Earthcaller Franzahl", 53.98, 90.39)
writ(94349, 264149, 15080, "Heavy Scorpid Helm", 35, "Silithus", "Zannok Hidepiercer", 82, 17.74)
writ(94350, 264150, 15092, "Runic Leather Bracers", 35, "Western Plaguelands", "Fallen Adventurer", 38.2, 72.41)
writ(94351, 264151, 15071, "Frostsaber Boots", 35, "Winterspring", "Blixxrak", 61.67, 37.83)
writ(94352, 264152, 14130, "Wizardweave Turban", 35, "Azshara", "Joy Ar'nareth", 30.02, 40.14)
writ(94353, 264153, 14046, "Runecloth Bag", 35, "Blasted Lands", "Kum'isha the Collector", 51.98, 35.65)
writ(94354, 264154, 13864, "Runecloth Boots", 35, "Burning Steppes", "Gorzeeki Wildeyes", 12.44, 31.63)
writ(94355, 264155, 10036, "Tuxedo Jacket", 35, "Deadwind Pass", "Hastings", 46.99, 75.32)
writ(94356, 264156, 14108, "Felcloth Boots", 35, "Eastern Plaguelands", "Egan", 11.36, 26.6)
writ(94357, 264157, 22251, "Cenarion Herb Bag", 35, "Mount Hyjal", "Noruu", 68.73, 48.01)
writ(94358, 264158, 10025, "Shadoweave Mask", 35, "Silithus", "Hermit Ortell", 67.19, 69.76)
writ(94359, 264159, 14141, "Ghostweave Vest", 35, "Western Plaguelands", "An Old Tombstone", 49.88, 77.5)
writ(94360, 264160, 21340, "Soul Pouch", 35, "Winterspring", "Zelizax", 57.62, 88.08)

-- Favor is estimated from player reports. Each bundle is a complete alternative.
local function crate(id, name, favor, bundles)
    R.names[id] = "Waylaid Crate: " .. name
    for _, bundle in ipairs(bundles) do
        R.names[bundle[1]] = bundle[3]
    end
    table.insert(R.crates, { id = id, name = name, favor = favor, bundles = bundles })
end

crate(248682, "Apprentice Herbs", 5, {
    { 2447, 20, "Peacebloom" },
    { 765, 20, "Silverleaf" },
    { 2449, 10, "Earthroot" },
    { 785, 10, "Mageroyal" },
    { 2450, 10, "Briarthorn" },
})
crate(248683, "Apprentice Ore", 5, {
    { 2770, 20, "Copper Ore" },
    { 2771, 20, "Tin Ore" },
})
crate(248684, "Apprentice Textiles", 5, {
    { 2589, 40, "Linen Cloth" },
    { 2318, 20, "Light Leather" },
})
crate(248685, "Apprentice Curiosities", 5, {
    { 10940, 20, "Strange Dust" },
    { 10939, 4, "Greater Magic Essence" },
    { 10978, 6, "Small Glimmering Shard" },
    { 11084, 2, "Large Glimmering Shard" },
})
crate(248686, "Journeyman Herbs", 10, {
    { 3820, 10, "Stranglekelp" },
    { 2453, 10, "Bruiseweed" },
    { 3355, 10, "Wild Steelbloom" },
    { 3369, 10, "Grave Moss" },
    { 3356, 10, "Kingsblood" },
})
crate(248687, "Journeyman Ore", 10, {
    { 2775, 10, "Silver Ore" },
    { 2772, 20, "Iron Ore" },
})
crate(248688, "Journeyman Textiles", 10, {
    { 2592, 20, "Wool Cloth" },
    { 4306, 40, "Silk Cloth" },
    { 2319, 20, "Medium Leather" },
})
crate(248689, "Journeyman Curiosities", 10, {
    { 11083, 20, "Soul Dust" },
    { 11082, 4, "Greater Astral Essence" },
    { 11138, 6, "Small Glowing Shard" },
    { 11139, 2, "Large Glowing Shard" },
})
crate(248690, "Earthly Expert Herbs", 15, {
    { 3357, 20, "Liferoot" },
    { 3818, 10, "Fadeleaf" },
    { 3821, 10, "Goldthorn" },
    { 3358, 10, "Khadgar's Whisker" },
})
crate(248691, "Flowering Expert Herbs", 15, {
    { 3819, 10, "Wintersbite" },
    { 4625, 10, "Firebloom" },
    { 8831, 20, "Purple Lotus" },
    { 8836, 10, "Arthas' Tears" },
})
crate(248692, "Expert Ore", 15, {
    { 2776, 10, "Gold Ore" },
    { 3858, 20, "Mithril Ore" },
})
crate(248693, "Expert Textiles", 15, {
    { 4338, 40, "Mageweave Cloth" },
    { 4234, 20, "Heavy Leather" },
})
crate(248694, "Expert Curiosities", 15, {
    { 11137, 20, "Vision Dust" },
    { 11135, 4, "Greater Mystic Essence" },
    { 11177, 6, "Small Radiant Shard" },
    { 11178, 2, "Large Radiant Shard" },
})
crate(248695, "Earthly Artisan Herbs", 20, {
    { 13464, 10, "Golden Sansam" },
    { 8838, 20, "Sungrass" },
    { 8839, 10, "Blindweed" },
    { 8845, 10, "Ghost Mushroom" },
    { 8846, 10, "Gromsblood" },
})
crate(248696, "Flowering Artisan Herbs", 20, {
    { 13463, 20, "Dreamfoil" },
    { 13465, 20, "Mountain Silversage" },
    { 13466, 20, "Plaguebloom" },
    { 13467, 20, "Icecap" },
})
crate(248697, "Artisan Ore", 20, {
    { 7911, 10, "Truesilver Ore" },
    { 10620, 20, "Thorium Ore" },
    { 11370, 20, "Dark Iron Ore" },
})
crate(248698, "Artisan Textiles", 20, {
    { 14047, 40, "Runecloth" },
    { 4304, 20, "Thick Leather" },
    { 8170, 20, "Rugged Leather" },
})
crate(248699, "Artisan Curiosities", 20, {
    { 11176, 20, "Dream Dust" },
    { 11175, 4, "Greater Nether Essence" },
    { 14343, 6, "Small Brilliant Shard" },
    { 14344, 2, "Large Brilliant Shard" },
})
crate(248702, "Apprentice Fabrics", 10, {
    { 4231, 2, "Cured Light Hide" },
    { 2996, 20, "Bolt of Linen Cloth" },
})
crate(248703, "Apprentice Ingots", 10, {
    { 2840, 20, "Copper Bar" },
    { 3576, 20, "Tin Bar" },
    { 2841, 10, "Bronze Bar" },
})
crate(248704, "Apprentice Parts", 10, {
    { 4359, 16, "Handful of Copper Bolts" },
    { 4361, 16, "Copper Tube" },
    { 4363, 4, "Copper Modulator" },
})
crate(248705, "Journeyman Fabrics", 20, {
    { 2997, 6, "Bolt of Woolen Cloth" },
    { 4305, 10, "Bolt of Silk Cloth" },
    { 4233, 2, "Cured Medium Hide" },
})
crate(248706, "Journeyman Ingots", 20, {
    { 2842, 10, "Silver Bar" },
    { 3575, 20, "Iron Bar" },
})
crate(248707, "Journeyman Parts", 20, {
    { 4371, 8, "Bronze Tube" },
    { 4375, 7, "Whirring Bronze Gizmo" },
    { 4382, 4, "Bronze Framework" },
    { 10558, 45, "Gold Power Core" },
})
crate(248708, "Expert Fabrics", 30, {
    { 4339, 8, "Bolt of Mageweave" },
    { 4236, 2, "Cured Heavy Hide" },
})
crate(248709, "Expert Ingots", 30, {
    { 3860, 20, "Mithril Bar" },
    { 3859, 15, "Steel Bar" },
    { 3577, 10, "Gold Bar" },
})
crate(248710, "Expert Parts", 30, {
    { 4387, 8, "Iron Strut" },
    { 10559, 5, "Mithril Tube" },
    { 10560, 12, "Unstable Trigger" },
    { 10561, 5, "Mithril Casing" },
})
crate(248711, "Artisan Fabrics", 40, {
    { 14048, 8, "Bolt of Runecloth" },
    { 8172, 2, "Cured Thick Hide" },
})
crate(248712, "Artisan Ingots", 40, {
    { 11371, 2, "Dark Iron Bar" },
    { 6037, 10, "Truesilver Bar" },
    { 12359, 20, "Thorium Bar" },
})
crate(248713, "Artisan Parts", 40, {
    { 15994, 5, "Thorium Widget" },
    { 18631, 5, "Truesilver Transformer" },
    { 16000, 2, "Thorium Tube" },
})
