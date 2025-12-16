
# Expand mega-blocklist to include Belarus, Syria, Cuba, and Venezuela
# Add major state media, government portals, and propaganda outlets for these countries.

# Existing sets: Russia, Iran, North Korea
russia_domains = [
    "rt.com","sputniknews.com","tass.com","ria.ru","tvzvezda.ru","vesti.ru","1tv.ru","ntv.ru",
    "gazeta.ru","lenta.ru","iz.ru","rg.ru","rbc.ru","kommersant.ru","vedomosti.ru","life.ru",
    "mk.ru","kp.ru","pravda.ru","regnum.ru","ura.news","vz.ru","tsargrad.tv","aif.ru",
    "360tv.ru","smotrim.ru","news.ru","news2.ru","news-front.info","rusvesna.su","eadaily.com",
    "fontanka.ru","argumenti.ru","svpressa.ru","pravda-tv.ru","ren.tv","ok.ru","mail.ru","yandex.ru",
    "yaplakal.com","pikabu.ru","rutube.ru","vc.ru","tjournal.ru","riafan.ru","politnavigator.net",
    "kremlin.ru","government.ru","duma.gov.ru","council.gov.ru","mid.ru","mil.ru","roskomnadzor.gov.ru",
    "genproc.gov.ru","supcourt.ru","cbr.ru","rosgvardia.gov.ru","mvd.ru","gosuslugi.ru"
]

iran_domains = [
    "newsstand7.com","usjournal.net","usjournal.us","twtoday.net","rpfront.com","ahtribune.com",
    "awdnews.com","criticalstudies.org","americanheraldtribune.com"
]

nk_domains = [
    "airkoryo.com.kp","cooks.org.kp","friend.com.kp","gnu.rep.kp","kcna.kp","naenara.com.kp",
    "rodong.rep.kp","kass.org.kp","korfilm.com.kp","ma.gov.kp","nta.gov.kp","kptc.kp"
]

# Belarus major state media and government portals
belarus_domains = [
    "belta.by","sb.by","sputnik.by","ont.by","tvr.by","belarus.by","president.gov.by","gov.by",
    "minsknews.by","belarus24.by","belarusbank.by","belarusinfo.by"
]

# Syria major state media and government portals
syria_domains = [
    "sana.sy","syriatimes.sy","syrianews.cc","presidency.sy","moed.gov.sy","moi.gov.sy","mofa.gov.sy"
]

# Cuba major state media and government portals
cuba_domains = [
    "granma.cu","juventudrebelde.cu","cubadebate.cu","radiohc.cu","trabajadores.cu","presidencia.gob.cu",
    "minrex.gob.cu","cubaminrex.cu"
]

# Venezuela major state media and government portals
venezuela_domains = [
    "avn.info.ve","vtv.gob.ve","correodelorinoco.gob.ve","mppef.gob.ve","mppre.gob.ve","presidencia.gob.ve",
    "minci.gob.ve","ciudadccs.info","ultimasnoticias.com.ve","eluniversal.com","noticias24.com"
]

# Combine all exact domains
exact_domains = sorted(set(russia_domains + iran_domains + nk_domains + belarus_domains + syria_domains + cuba_domains + venezuela_domains))

# Country TLDs
country_tlds = ["ru","su","рф","cn","hk","ir","kp","by","sy","cu","ve"]

# High-risk generic TLDs (previous list)
high_risk_tlds = [
    "xyz","top","club","click","work","loan","gq","cf","ml","tk","zip","mov","cam","date","men",
    "stream","download","party","science","review","country","bid","win","accountant","faith","racing",
    "cricket","link","pics","photo","photos","pw","buzz","fit","rest","host","space","website","press",
    "bar","trade","webcam","sex","porn","adult","xxx","asia","monster","cyou","icu","vip","shop","cloud",
    "online","site","fun","live","lol","wang","kim","red","blue","black","pink","green","gold","silver","gratis"
]

# Build regex rules
regex_lines = [f"(^|\\.){tld}$" for tld in sorted(set(country_tlds))] + [f"(^|\\.){tld}$" for tld in sorted(set(high_risk_tlds))]

# Write files
with open("mega-blocklist-exact-global.txt","w",encoding="utf-8") as f:
    for d in exact_domains:
        f.write(d+"\n")

with open("mega-blocklist-regex-global.txt","w",encoding="utf-8") as f:
    for r in regex_lines:
        f.write(r+"\n")

print({
    "exact_file":"mega-blocklist-exact-global.txt",
    "regex_file":"mega-blocklist-regex-global.txt",
    "exact_count":len(exact_domains),
    "regex_count":len(regex_lines)
})
