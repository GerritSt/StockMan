// The words on the phone. English on the left, farmers' Afrikaans on the right.
// Those without a mark are in the app already. Those marked new come with this page.
const AF={
'Farm':'Plaas','Work':'Werk','Herd':'Trop','Cows':'Koeie','Heifers':'Verse','Bulls':'Bulle','Steers':'Osse','Calves':'Kalwers','Groups and camps':'Groepe en kampe','Group 1':'Groep 1','Group 2':'Groep 2',
'100 cattle, 4 groups':'100 beeste, 4 groepe','42 cattle':'42 beeste','31 cattle':'31 beeste','In Ridge':'In Ridge','In River':'In River','Sample farm, nothing here is real':'Voorbeeldplaas, niks hier is eg nie',
'Settings':'Instellings', // new
'You':'Jy', // new
'Your details':'Jou besonderhede', // new, was Your account / Jou rekening
'Close':'Maak toe','Change':'Verander','Add':'Sit by','Photo':'Foto','Name':'Naam','Email':'E-pos','Sign in with':'Teken in met','Email and password':'E-pos en wagwoord','Password':'Wagwoord','Sign out':'Teken uit',
'Not yet':'Nog nie','On this farm':'Op hierdie plaas','Cancel':'Kanselleer','Back':'Terug',
'Language (Taal)':'Taal (Language)','Language':'Taal','Only this phone changes. The others on the farm keep their own.':'Net hierdie foon verander. Die ander op die plaas hou hulle eie taal.',
'The farm':'Die plaas', // new
'Name of the farm':'Naam van die plaas','Photo of the farm':'Foto van die plaas','Add your own':'Sit jou eie by','Your own photo':'Jou eie foto',
'People on the farm':'Mense op die plaas', // new, was People
'You are the farmer':'Jy is die boer', // new
'You are a worker':'Jy is ’n werker', // new
'Medicine we use':'Medisyne wat ons gebruik', // new, was Medicine
'4 products you used before':'4 middels wat jy al gebruik het',
'My records':'My rekords', // new
'Where are my records?':'Waar is my rekords?','On this phone and online':'Op hierdie foon en aanlyn',
'On this phone first, so everything works without signal.':'Eers op hierdie foon, so alles werk sonder sein.',
'With signal they go online by themselves, and the others on the farm see them.':'Met sein gaan hulle vanself aanlyn, en die ander op die plaas sien hulle.',
'Get my records in Excel':'Kry my rekords in Excel', // new, was Take my records out
'Everything in one file':'Alles in een lêer', // new
'Another farm':'’n Ander plaas', // new
'Go to my own farm':'Gaan na my eie plaas','The sample farm stays here':'Die voorbeeldplaas bly hier','Join a farm':'Kom by ’n plaas','With the code someone gave you':'Met die kode wat iemand vir jou gegee het',
'Photo, people and medicine':'Foto, mense en medisyne','People and medicine':'Mense en medisyne', // new
'Your own, or join one':'Jou eie, of kom by een', // new
'Talk to us':'Praat met ons', // new, was Send feedback
'Tell us what is wrong or missing':'Sê vir ons wat verkeerd is of kort','Something wrong or missing?':'Iets verkeerd, of kort iets?', // new
'About StockMan':'Oor StockMan', // new
'Version {v}':'Weergawe {v}','StockMan’s own farm photo':'StockMan se eie plaasfoto', // new
'Something is wrong':'Iets is verkeerd','I miss something':'Iets kort','I like this':'Ek hou hiervan','We say it differently':'Ons sê dit anders',
'Farmer':'Boer','Foreman':'Voorman','Worker':'Werker','{name}, you':'{name}, jy','Invite someone':'Nooi iemand','Add a product':'Sit ’n middel by','Vaccinate':'Ent','Deworm':'Doseer','Treat':'Dokter','Dip':'Dip',
'Your name':'Jou naam','Call me {to}':'Noem my {to}','Call it {to}':'Noem dit {to}','Type another name':'Tik ’n ander naam in','Your name is {to}':'Jou naam is {to}','{was} is now {to}':'{was} is nou {to}',
'Old password':'Ou wagwoord','New password, at least 8 characters':'Nuwe wagwoord, ten minste 8 tekens','Tap to fill in':'Tik om in te vul','Change the password':'Verander die wagwoord','Enter the old password':'Tik die ou wagwoord in','Enter a new password':'Tik ’n nuwe wagwoord in','Your password is changed':'Jou wagwoord is verander',
'Needs signal. You stay signed in on this phone.':'Het sein nodig. Jy bly op hierdie foon ingeteken.',
'Sign out?':'Teken uit?','Your records stay on this phone. You need signal to sign in again.':'Jou rekords bly op hierdie foon. Jy het sein nodig om weer in te teken.',
'You are signed out':'Jy is uitgeteken','Sign in again':'Teken weer in', // only on this drawing
'Add photo':'Sit foto by','Change photo':'Verander foto','Remove photo':'Haal foto af','The photo is saved':'Die foto is gestoor','Photo removed':'Foto afgehaal','Photo of you':'Foto van jou',
'This works as it does today':'Dit werk soos dit vandag werk', // only on this drawing
};
// Sentences for the third design. All new. The words between * can be tapped.
const SAY={en:{
farmer:'You are *{name}|me*, the farmer of *{farm}|farm*.',worker:'You are *{name}|me*, a worker on {farm}.',lang:'StockMan speaks *English|lang* on this phone.',
rec:'Your records are *on this phone and online|where*.',xl:'You can *get them in Excel|excel*.',ppl:'*3 people|people* work on the farm, with *4 kinds of medicine|med*.',
pic0:'The first page shows *StockMan’s photo|fpic*.',pic1:'The first page shows *your own photo|fpic*.',go:'You can go to *your own farm|own*, or *join a farm|join*.',talk:'Is something wrong or missing? *Talk to us|talk*.',end:'You sign in with {mail}. *Sign out|out*. This is *StockMan {v}|about*.'},
af:{farmer:'Jy is *{name}|me*, die boer van *{farm}|farm*.',worker:'Jy is *{name}|me*, ’n werker op {farm}.',lang:'StockMan praat *Afrikaans|lang* op hierdie foon.',
rec:'Jou rekords is *op hierdie foon en aanlyn|where*.',xl:'Jy kan hulle *in Excel kry|excel*.',ppl:'*3 mense|people* werk op die plaas, met *4 soorte medisyne|med*.',
pic0:'Die eerste blad wys *StockMan se foto|fpic*.',pic1:'Die eerste blad wys *jou eie foto|fpic*.',go:'Jy kan na *jou eie plaas|own* gaan, of *by ’n plaas kom|join*.',talk:'Is iets verkeerd, of kort iets? *Praat met ons|talk*.',end:'Jy teken in met {mail}. *Teken uit|out*. Dit is *StockMan {v}|about*.'}};
