// Collection de sorts de la saison Parchomancie (EMU129-300, EMU129-368), d'après Dofus Retro : un livre ouvert, avec les
// sorts de la classe et le deck à gauche, les cartes des sorts de parchemins et leurs filtres à droite. Le livre est celui
// des documents du jeu, les icônes, les médaillons et les boutons sont ceux du Retro (tools/retro-ui) ; seuls les
// panneaux sont dessinés ici.
class dofus.graphics.gapi.ui.SpellsCollection extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aSpells;
   var _btnClose;
   var _btnNextDeck;
   var _btnPreviousDeck;
   var _btnReset;
   var _lstSpells;
   var _nOrigin;
   var _nOwned;
   var _nType;
   var _nDropTime;
   var _nPressX;
   var _sDeckName;
   var _sfiSearch;
   var _ssSheet;
   var _tiDeckName;
   var _tiLevelFrom;
   var _tiLevelTo;
   var _tiSearch;
   var _mcBook;
   var _mcPages;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var drawRoundRect;
   var gapi;
   var getNextHighestDepth;
   var _xmouse;
   var unloadThis;
   static var CLASS_NAME = "SpellsCollection";
   // Catégories, types et origines des sorts, numérotés comme dans Dofus Retro
   static var CLASS_CATEGORY = 10;
   static var TYPES = [{id:3,icon:"SpellTypeFire",color:13047578},{id:1,icon:"SpellTypeWater",color:2976718},{id:4,icon:"SpellTypeEarth",color:8014888},{id:5,icon:"SpellTypeNeutral",color:7237230},{id:2,icon:"SpellTypeAir",color:5217837},{id:6,icon:"SpellTypeMulti",color:7033759},{id:8,icon:"SpellTypeSummon",color:9713206},{id:7,icon:"SpellTypeBoost",color:11831320},{id:9,icon:"SpellTypeHeal",color:9721483}];
   static var OWNED = 1;
   static var MISSING = 2;
   static var FILTERS = [{name:"_btnDropped",look:"Monster",origin:1,text:"TR2_SPELLS_COLLECTION_UI_FILTER_3"},{name:"_btnUnknown",look:"Unknown",origin:3,text:"TR2_SPELLS_COLLECTION_UI_FILTER_5"},{name:"_btnOwned",look:"Valid",owned:1,text:"TR2_SPELLS_COLLECTION_UI_FILTER_1"},{name:"_btnMissing",look:"Close",owned:2,text:"TR2_SPELLS_COLLECTION_UI_FILTER_2"}];
   static var MAX_LEVEL = 200;
   static var MAX_NAME_LENGTH = 20;
   // Le nom part une fois le joueur arrêté d'écrire
   static var RENAME_DELAY = 800;
   static var DROP_DELAY = 700;
   // Les deux pages du livre
   static var LEFT = 92;
   static var LEFT_WIDTH = 272;
   static var RIGHT = 386;
   static var RIGHT_WIDTH = 278;
   // Les dessins d'une case (fond, bord, cadre du survol) sont faits pour cette taille et ne se redimensionnent pas seuls
   static var SLOT_SIZE = 27;
   static var SLOT_STEP = 28;
   static var SLOTS_IN_ROW = 7;
   static var SLOTS_X = 131;
   static var DECK_Y = 280;
   static var CLASS_SLOT = 42;
   static var CLASS_STEP = 53;
   static var CLASS_Y = 116;
   static var FILTERS_Y = 88;
   static var FILTERS_X = 596;
   static var FILTER_STEP = 14;
   static var FILTER_SIZE = 13;
   // Les deux premiers filtres disent l'origine, les deux autres si le joueur connaît le sort
   static var FILTER_GAP = 8;
   static var MEDAL_SIZE = 24;
   static var LIST_X = 414;
   static var LIST_Y = 110;
   static var LIST_WIDTH = 248;
   static var LIST_ROWS = 6;
   static var TYPE_X = 399;
   static var TYPE_STEP = 26;
   static var TYPE_RADIUS = 11;
   static var RING_STEPS = 24;
   static var SHEET_RIGHT = 352;
   static var PANEL = 12169359;
   static var PAPER = 15854554;
   static var INK = 5327420;
   static var ORANGE = 16736512;
   function SpellsCollection()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.gapi.getUIComponent("Banner").shortcuts.setCurrentTab("Spells");
   }
   function destroy()
   {
      this.sendDeckName();
      this.api.datacenter.Player.Spells.removeEventListener("modelChanged",this);
      this.api.datacenter.Player.SpellDecks.removeEventListener("decksChanged",this);
      this.gapi.hideTooltip();
   }
   function callClose()
   {
      if(this._ssSheet != undefined)
      {
         this.showSheet(undefined);
      }
      else
      {
         this.unloadThis();
      }
      return true;
   }
   function createChildren()
   {
      this._nOwned = OWNED;
      this._nOrigin = 0;
      this._nType = 0;
      this._aSpells = this.getSeasonSpells();
      this.attachMovie("UI_Book","_mcBook",this.getNextHighestDepth());
      // Le livre arrête les clics : la carte ne doit pas les recevoir
      this._mcBook.onRelease = function()
      {
      };
      this._mcBook.useHandCursor = false;
      this._mcPages = this.createEmptyMovieClip("_mcPages",this.getNextHighestDepth());
      this.createButton("_btnClose",652,46,16,16,{backgroundDown:"ButtonCloseDown",backgroundUp:"ButtonCloseUp"});
      this.createClassSpells();
      this.createDeck();
      this.createProgress();
      this.createFilters();
      this.createList();
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.refresh});
   }
   function createLabel(sName, nX, nY, nWidth, nHeight, sStyle, bMultiline)
   {
      this.attachMovie("Label",sName,this.getNextHighestDepth(),{_x:nX,_y:nY,styleName:sStyle,multiline:bMultiline == true,wordWrap:bMultiline == true});
      this[sName].setSize(nWidth,nHeight);
      return this[sName];
   }
   function createButton(sName, nX, nY, nWidth, nHeight, oParams)
   {
      oParams._x = nX;
      oParams._y = nY;
      oParams.styleName = oParams.styleName == undefined ? "OrangeButton" : oParams.styleName;
      this.attachMovie("Button",sName,this.getNextHighestDepth(),oParams);
      this[sName].setSize(nWidth,nHeight);
      this.listenTo(this[sName]);
      return this[sName];
   }
   function createInput(sName, nX, nY, nWidth, nMaxChars, sRestrict)
   {
      this.drawRoundRect(this._mcPages,nX,nY,nWidth,17,3,PANEL,100);
      this.drawRoundRect(this._mcPages,nX + 1,nY + 1,nWidth - 2,15,2,PAPER,100);
      this.attachMovie("TextInput",sName,this.getNextHighestDepth(),{_x:nX + 2,_y:nY,styleName:"BrownLeftSmallLabel",maxChars:nMaxChars,restrict:sRestrict});
      this[sName].setSize(nWidth - 4,17);
      return this[sName];
   }
   function createSlot(sName, nX, nY, nSize, bDraggable)
   {
      this.attachMovie("Container",sName,this.getNextHighestDepth(),{_x:nX,_y:nY,backgroundRenderer:"UI_SpellsContainerBackground",borderRenderer:"UI_SpellsContainerBorder",highlightRenderer:"UI_SpellsContainerHighLight",dragAndDrop:bDraggable,styleName:"none",margin:2,enabled:true});
      this[sName].setSize(nSize,nSize);
      this.scaleSlotDrawings(this[sName],nSize * 100 / SLOT_SIZE);
      this.listenTo(this[sName]);
      return this[sName];
   }
   // Sans cela, le cadre du survol ne couvre que le coin d'une grande case (EMU129-468)
   function scaleSlotDrawings(ctr, nScale)
   {
      ctr._mcBg._xscale = ctr._mcBg._yscale = nScale;
      ctr._mcBorder._xscale = ctr._mcBorder._yscale = nScale;
      ctr._mcHighlight._xscale = ctr._mcHighlight._yscale = nScale;
   }
   // Le bandeau d'un chapitre : il part du bord de la page et finit en rond, sur un médaillon
   function createTitle(sName, nX, nY, nWidth, sMedal)
   {
      this.drawRoundRect(this._mcPages,nX,nY,nWidth,22,{tl:0,bl:0,tr:11,br:11},PANEL,100);
      this.createPicture("_mcMedal" + sName,nX + nWidth - MEDAL_SIZE,nY + 11 - MEDAL_SIZE / 2,MEDAL_SIZE,sMedal);
      return this.createLabel(sName,nX + 9,nY + 2,nWidth - MEDAL_SIZE - 7,18,"BrownLeftBigBoldLabel");
   }
   // Un dessin du jeu ramené à la taille voulue ; sans nom de symbole, celui de la classe du joueur
   function createPicture(sName, nX, nY, nSize, sLinkage)
   {
      var mcHolder = this.createEmptyMovieClip(sName,this.getNextHighestDepth());
      mcHolder._x = nX;
      mcHolder._y = nY;
      if(sLinkage == undefined)
      {
         mcHolder.attachMovie("Loader","_ldrPicture",1,{scaleContent:true,contentPath:dofus.Constants.BREEDS_BACK_PATH + this.api.datacenter.Player.Guild + ".swf"});
         mcHolder._ldrPicture.setSize(nSize,nSize);
         return undefined;
      }
      mcHolder.attachMovie(sLinkage,"_mcPicture",1);
      this.addToQueue({object:this,method:dofus.graphics.gapi.ui.SeasonProgress.fitPicture,params:[mcHolder._mcPicture,nSize]});
   }
   // Les deux colonnes ont des boutons et des cases : tous répondent au survol et au clic
   function listenTo(mcControl)
   {
      mcControl.addEventListener("click",this);
      mcControl.addEventListener("over",this);
      mcControl.addEventListener("out",this);
   }
   function createClassSpells()
   {
      this.createTitle("_lblClass",83,48,206);
      this.createLabel("_lblClassHelp",LEFT,74,LEFT_WIDTH,38,"BrownLeftExtraSmallLabel",true);
      var i = 0;
      while(i < 5)
      {
         // Le passif est à part
         var nX = LEFT - 4 + i * CLASS_STEP + (i == 4 ? 20 : 0);
         this.drawRoundRect(this._mcPages,nX - 4,CLASS_Y - 4,CLASS_SLOT + 8,CLASS_SLOT + 8,4,PANEL,100);
         this.createSlot("_ctrClass" + i,nX,CLASS_Y,CLASS_SLOT,i < 4);
         this["_ctrClass" + i].addEventListener("drag",this);
         i = i + 1;
      }
      this.drawRoundRect(this._mcPages,LEFT + 4 * CLASS_STEP + 1,CLASS_Y,1,CLASS_SLOT,0,PANEL,100);
   }
   function createDeck()
   {
      this.createTitle("_lblDeck",83,176,206,"DeckIcon");
      this.createLabel("_lblDeckHelp",LEFT,202,LEFT_WIDTH,38,"BrownLeftExtraSmallLabel",true);
      this.createPicture("_mcDeckBook",SLOTS_X - 7,246,24,"UI_BannerBookIcon");
      this.createInput("_tiDeckName",SLOTS_X + 14,250,SLOTS_IN_ROW * SLOT_STEP - 14,MAX_NAME_LENGTH);
      this.drawRoundRect(this._mcPages,SLOTS_X - 5,DECK_Y - 5,SLOTS_IN_ROW * SLOT_STEP + 7,2 * SLOT_STEP + 7,4,PANEL,100);
      this.createButton("_btnPreviousDeck",SLOTS_X - 26,DECK_Y + 20,14,14,{backgroundDown:"ButtonNormalDown",backgroundUp:"ButtonNormalUp",label:"<"});
      this.createButton("_btnNextDeck",SLOTS_X + SLOTS_IN_ROW * SLOT_STEP + 9,DECK_Y + 20,14,14,{backgroundDown:"ButtonNormalDown",backgroundUp:"ButtonNormalUp",label:">"});
      var i = 0;
      while(i < dofus.managers.SpellDecksManager.CAPACITY)
      {
         var ctr = this.createSlot("_ctrDeck" + (i + 1),SLOTS_X + 1 + i % SLOTS_IN_ROW * SLOT_STEP,DECK_Y + Math.floor(i / SLOTS_IN_ROW) * SLOT_STEP,SLOT_SIZE,true);
         ctr.addEventListener("drag",this);
         ctr.addEventListener("drop",this);
         i = i + 1;
      }
   }
   // Une pastille par type de sort : l'anneau dit combien le joueur en connaît, un clic les montre seuls
   function createProgress()
   {
      var i = 0;
      while(i < TYPES.length)
      {
         var mcType = this.createEmptyMovieClip("_btnType" + TYPES[i].id,this.getNextHighestDepth());
         mcType._x = TYPE_X;
         mcType._y = LIST_Y + TYPE_RADIUS + i * TYPE_STEP;
         mcType.createEmptyMovieClip("_mcRing",1);
         mcType.attachMovie(TYPES[i].icon,"_mcIcon",2);
         this.addToQueue({object:this,method:this.fitTypeIcon,params:[mcType._mcIcon]});
         mcType.onRelease = function()
         {
            this._parent.chooseFilter(this._name);
         };
         mcType.onRollOver = function()
         {
            this._parent.over({target:this});
         };
         mcType.onRollOut = mcType.onReleaseOutside = function()
         {
            this._parent.out();
         };
         i = i + 1;
      }
   }
   function fitTypeIcon(mcIcon)
   {
      var nSize = TYPE_RADIUS + 3;
      dofus.graphics.gapi.ui.SeasonProgress.fitPicture(mcIcon,nSize);
      mcIcon._x -= nSize / 2;
      mcIcon._y -= nSize / 2;
   }
   function drawType(oType, nOwned, nTotal)
   {
      var mcType = this["_btnType" + oType.id];
      var mcRing = mcType._mcRing;
      mcRing.clear();
      mcRing.beginFill(PAPER,100);
      this.drawArc(mcRing,1);
      mcRing.endFill();
      mcRing.lineStyle(2.5,PANEL,100);
      this.drawArc(mcRing,1);
      if(nTotal > 0 && nOwned > 0)
      {
         mcRing.lineStyle(2.5,oType.color,100);
         this.drawArc(mcRing,nOwned / nTotal);
      }
      if(oType.id == this._nType)
      {
         mcRing.lineStyle();
         mcRing.beginFill(ORANGE,100);
         mcRing.moveTo(- TYPE_RADIUS - 7,-5);
         mcRing.lineTo(- TYPE_RADIUS - 2,0);
         mcRing.lineTo(- TYPE_RADIUS - 7,5);
         mcRing.endFill();
      }
   }
   // Un arc de cercle qui part du haut, dans le sens des aiguilles
   function drawArc(mc, nPart)
   {
      mc.moveTo(0,- TYPE_RADIUS);
      var nSteps = Math.ceil(RING_STEPS * nPart);
      var i = 1;
      while(i <= nSteps)
      {
         var nAngle = Math.PI * 2 * nPart * i / nSteps;
         mc.lineTo(TYPE_RADIUS * Math.sin(nAngle),- TYPE_RADIUS * Math.cos(nAngle));
         i = i + 1;
      }
   }
   function createFilters()
   {
      this.createTitle("_lblSpells",381,48,206,"SpellIcon");
      this.createLabel("_lblDragHelp",RIGHT,72,RIGHT_WIDTH,16,"BrownCenterExtraSmallLabel");
      this.createPicture("_mcLoupe",RIGHT + 2,FILTERS_Y - 1,18,"Loupe");
      this.createInput("_tiSearch",RIGHT + 21,FILTERS_Y,61,30);
      this._sfiSearch = new dofus.graphics.gapi.controls.SearchField(this,this.api,this._tiSearch,1,"TR2_SEARCH");
      this.createLabel("_lblLevelFrom",RIGHT + 82,FILTERS_Y,50,17,"BrownRightExtraSmallLabel");
      this.createInput("_tiLevelFrom",RIGHT + 134,FILTERS_Y,26,3,"0-9");
      this.createLabel("_lblLevelTo",RIGHT + 160,FILTERS_Y,12,17,"BrownCenterExtraSmallLabel");
      this.createInput("_tiLevelTo",RIGHT + 172,FILTERS_Y,28,3,"0-9");
      var i = 0;
      while(i < FILTERS.length)
      {
         var nX = FILTERS_X + i * FILTER_STEP + (FILTERS[i].owned == undefined ? 0 : FILTER_GAP);
         this.createButton(FILTERS[i].name,nX,FILTERS_Y + 2,FILTER_SIZE,FILTER_SIZE,{backgroundDown:"Button" + FILTERS[i].look + "Down",backgroundUp:"Button" + FILTERS[i].look + "Up",toggle:true});
         i = i + 1;
      }
      this.createButton("_btnReset",634,53,FILTER_SIZE,FILTER_SIZE,{backgroundDown:"ButtonResetDown",backgroundUp:"ButtonResetUp"});
   }
   // Deux cartes par ligne : la liste du jeu n'a qu'une colonne, chacune de ses lignes en porte donc une paire
   function createList()
   {
      var nHeight = LIST_ROWS * dofus.graphics.gapi.ui.spellscollection.SpellsCollectionItem.HEIGHT;
      this.drawRoundRect(this._mcPages,LIST_X - 4,LIST_Y - 2,LIST_WIDTH + 6,nHeight + 4,4,PANEL,100);
      this.attachMovie("List","_lstSpells",this.getNextHighestDepth(),{_x:LIST_X,_y:LIST_Y,styleName:"SpellCardList",cellRenderer:"SpellsCollectionItem",rowHeight:dofus.graphics.gapi.ui.spellscollection.SpellsCollectionItem.HEIGHT,multipleSelection:false});
      this._lstSpells.setSize(LIST_WIDTH,nHeight);
      this.createLabel("_lblNothing",LIST_X,LIST_Y + 100,LIST_WIDTH,20,"BrownCenterSmallLabel");
      this["_lblNothing"]._visible = false;
   }
   function initTexts()
   {
      var oLang = this.api.lang;
      this["_lblClass"].text = oLang.getText("CLASS_SPELLS");
      this["_lblClassHelp"].text = oLang.getText("TR2_HELP_BREED_SPELL_DESCRIPTION");
      this["_lblDeck"].text = oLang.getText("SPELLS_DECK");
      this["_lblDeckHelp"].text = oLang.getText("TR2_HELP_SPELLS_DECK");
      this["_lblDragHelp"].text = oLang.getText("TR2_HELP_DRAG_SPELLS");
      this["_lblSpells"].text = oLang.getText("PARCHOMANCIA_SPELLS");
      this["_lblLevelFrom"].text = oLang.getText("TR2_LEVEL_FROM");
      this["_lblLevelTo"].text = oLang.getText("TR2_LEVEL_TO");
      this["_lblNothing"].text = oLang.getText("TR2_SPELLS_COLLECTION_NO_SPELLS_FOUND");
      this.resetLevels();
      this.showChosenFilters();
   }
   function addListeners()
   {
      this._sfiSearch.addListeners(true);
      this._tiLevelFrom.addEventListener("change",this);
      this._tiLevelTo.addEventListener("change",this);
      this._tiDeckName.addEventListener("change",this);
      this._lstSpells.addEventListener("itemSelected",this);
      this._lstSpells.addEventListener("itemDrag",this);
      this.api.datacenter.Player.Spells.addEventListener("modelChanged",this);
      this.api.datacenter.Player.SpellDecks.addEventListener("decksChanged",this);
   }
   function resetLevels()
   {
      this._tiLevelFrom.text = "0";
      this._tiLevelTo.text = String(MAX_LEVEL);
   }
   // Tous les sorts que les parchemins de la saison apprennent, du plus commun au plus rare
   function getSeasonSpells()
   {
      var aSpells = [];
      var oTexts = this.api.lang.getSpellTexts();
      for(var sID in oTexts)
      {
         if(oTexts[sID].c != undefined && oTexts[sID].c != CLASS_CATEGORY)
         {
            var oSpell = new dofus.datacenter.Spell(Number(sID),1);
            aSpells.push({spell:oSpell,name:oSpell.name,level:oSpell.normalMinPlayerLevel,rarity:oSpell.category});
         }
      }
      aSpells.sortOn(["rarity","name"],[Array.NUMERIC,0]);
      return aSpells;
   }
   function getOwnedSpell(nSpellID)
   {
      return this.api.datacenter.Player.Spells.findFirstItem("ID",nSpellID).item;
   }
   function refresh()
   {
      this.refreshClassSpells();
      this.refreshDeck();
      this.decksChanged();
      var i = 0;
      while(i < this._aSpells.length)
      {
         var oEntry = this._aSpells[i];
         oEntry.owned = this.getOwnedSpell(oEntry.spell.ID);
         oEntry.isInDeck = this.isInDeck(oEntry.owned);
         i = i + 1;
      }
      this.refreshProgress();
      this.refreshList();
   }
   function isInDeck(oSpell)
   {
      // Le client compte « undefined » comme supérieur à tout nombre
      return oSpell.position != undefined && oSpell.position >= 1 && oSpell.position <= dofus.managers.SpellDecksManager.CAPACITY;
   }
   function refreshClassSpells()
   {
      var oTexts = this.api.lang.getSpellTexts();
      var aIDs = [];
      for(var sID in oTexts)
      {
         if(oTexts[sID].c == CLASS_CATEGORY && oTexts[sID].b == this.api.datacenter.Player.Guild)
         {
            aIDs.push(Number(sID));
         }
      }
      aIDs.sort(Array.NUMERIC);
      // Le passif, premier de sa classe, se met à la fin
      aIDs.push(aIDs.shift());
      var i = 0;
      while(i < 5)
      {
         var oOwned = this.getOwnedSpell(aIDs[i]);
         this["_ctrClass" + i].contentData = oOwned != undefined || aIDs[i] == undefined ? oOwned : new dofus.datacenter.Spell(aIDs[i],1);
         i = i + 1;
      }
   }
   function refreshDeck()
   {
      var aCells = [];
      var eaSpells = this.api.datacenter.Player.Spells;
      var i = 0;
      while(i < eaSpells.length)
      {
         if(this.isInDeck(eaSpells[i]))
         {
            aCells[eaSpells[i].position] = eaSpells[i];
         }
         i = i + 1;
      }
      i = 1;
      while(i <= dofus.managers.SpellDecksManager.CAPACITY)
      {
         this["_ctrDeck" + i].contentData = aCells[i];
         i = i + 1;
      }
   }
   function refreshProgress()
   {
      var oOwned = {};
      var oTotal = {};
      var i = 0;
      while(i < this._aSpells.length)
      {
         var nType = this._aSpells[i].spell.type;
         oTotal[nType] = (oTotal[nType] == undefined ? 0 : oTotal[nType]) + 1;
         if(this._aSpells[i].owned != undefined)
         {
            oOwned[nType] = (oOwned[nType] == undefined ? 0 : oOwned[nType]) + 1;
         }
         i = i + 1;
      }
      i = 0;
      while(i < TYPES.length)
      {
         var nID = TYPES[i].id;
         TYPES[i].owned = oOwned[nID] == undefined ? 0 : oOwned[nID];
         TYPES[i].total = oTotal[nID] == undefined ? 0 : oTotal[nID];
         this.drawType(TYPES[i],TYPES[i].owned,TYPES[i].total);
         i = i + 1;
      }
   }
   function refreshList()
   {
      var nFrom = Number(this._tiLevelFrom.text);
      var nTo = this._tiLevelTo.text == "" ? MAX_LEVEL : Number(this._tiLevelTo.text);
      var eaShown = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < this._aSpells.length)
      {
         var oEntry = this._aSpells[i];
         var bOwned = oEntry.owned != undefined;
         if((this._nOwned == 0 || bOwned == (this._nOwned == OWNED)) && (this._nOrigin == 0 || oEntry.spell.origin == this._nOrigin) && (this._nType == 0 || oEntry.spell.type == this._nType) && oEntry.level >= nFrom && oEntry.level <= nTo && this._sfiSearch.accepts(oEntry.name))
         {
            if(eaShown.length == 0 || eaShown[eaShown.length - 1].right != undefined)
            {
               eaShown.push({left:oEntry});
            }
            else
            {
               eaShown[eaShown.length - 1].right = oEntry;
            }
         }
         i = i + 1;
      }
      this._lstSpells.dataProvider = eaShown;
      this["_lblNothing"]._visible = eaShown.length == 0;
      // Proposé seulement quand un filtre cache des sorts
      this._btnReset._visible = this._nOwned != 0 || this._nOrigin != 0 || this._nType != 0 || nFrom > 0 || nTo < MAX_LEVEL || this._tiSearch.text != "";
   }
   function refreshSearch()
   {
      this.refreshList();
   }
   function modelChanged()
   {
      this.refresh();
   }
   function decksChanged()
   {
      var oDecks = this.api.datacenter.Player.SpellDecks;
      // Le nom que le joueur est en train d'écrire reste
      if(this._sDeckName == undefined)
      {
         this._tiDeckName.text = oDecks.getName(oDecks.current);
      }
   }
   function resetFilters()
   {
      this._nOwned = 0;
      this._nOrigin = 0;
      this._nType = 0;
      this.showChosenFilters();
      this._sfiSearch.clear();
      this.resetLevels();
      this.refreshList();
   }
   function showChosenFilters()
   {
      var i = 0;
      while(i < FILTERS.length)
      {
         this[FILTERS[i].name].selected = FILTERS[i].owned != undefined ? FILTERS[i].owned == this._nOwned : FILTERS[i].origin == this._nOrigin;
         i = i + 1;
      }
      i = 0;
      while(i < TYPES.length)
      {
         this.drawType(TYPES[i],TYPES[i].owned,TYPES[i].total);
         i = i + 1;
      }
   }
   // Un filtre cliqué une seconde fois s'enlève
   function chooseFilter(sName)
   {
      var i = 0;
      while(i < FILTERS.length)
      {
         if(FILTERS[i].name == sName)
         {
            if(FILTERS[i].owned != undefined)
            {
               this._nOwned = this._nOwned == FILTERS[i].owned ? 0 : FILTERS[i].owned;
            }
            else
            {
               this._nOrigin = this._nOrigin == FILTERS[i].origin ? 0 : FILTERS[i].origin;
            }
         }
         i = i + 1;
      }
      if(sName.substr(0,8) == "_btnType")
      {
         var nType = Number(sName.substr(8));
         this._nType = this._nType == nType ? 0 : nType;
      }
      this.showChosenFilters();
      this.refreshList();
   }
   function changeDeck(nStep)
   {
      this.sendDeckName();
      var oDecks = this.api.datacenter.Player.SpellDecks;
      this.api.network.Season.loadDeck((oDecks.current + nStep + oDecks.length) % oDecks.length);
   }
   function sendDeckName()
   {
      if(this._sDeckName == undefined)
      {
         return undefined;
      }
      _global.clearInterval(this["_nRenameInterval"]);
      var oDecks = this.api.datacenter.Player.SpellDecks;
      var sName = this._sDeckName;
      delete this._sDeckName;
      if(sName.length > 0 && sName != oDecks.getName(oDecks.current))
      {
         this.api.network.Season.renameDeck(oDecks.current,sName);
      }
   }
   // La fiche se met sur l'autre page : le sort cliqué reste visible
   function showSheet(oSpell, bRight)
   {
      var bSame = this._ssSheet.spell.ID == oSpell.ID;
      this._ssSheet.removeMovieClip();
      delete this._ssSheet;
      if(oSpell != undefined && !bSame)
      {
         this.attachMovie("SpellSheet","_ssSheet",this.getNextHighestDepth(),{_x:bRight == true ? SHEET_RIGHT : LEFT - 4,_y:44});
         this._ssSheet.addEventListener("close",this);
         this._ssSheet.spell = oSpell;
      }
   }
   function close(oEvent)
   {
      this.showSheet(undefined);
   }
   function getTypeTooltip(nType)
   {
      var i = 0;
      while(TYPES[i].id != nType)
      {
         i = i + 1;
      }
      return this.api.lang.getText("TR2_SPELL_TYPE_" + nType) + " : " + TYPES[i].owned + " / " + TYPES[i].total;
   }
   function getTooltip(sName, oContent)
   {
      if(oContent != undefined)
      {
         return oContent.name;
      }
      var i = 0;
      while(i < FILTERS.length)
      {
         if(FILTERS[i].name == sName)
         {
            return this.api.lang.getText(FILTERS[i].text);
         }
         i = i + 1;
      }
      if(sName.substr(0,8) == "_btnType")
      {
         return this.getTypeTooltip(Number(sName.substr(8)));
      }
      return sName == "_btnReset" ? this.api.lang.getText("RESET_ALL_FILTERS") : undefined;
   }
   function over(oEvent)
   {
      var sText = this.getTooltip(oEvent.target._name,oEvent.target.contentData);
      if(sText != undefined)
      {
         this.gapi.showTooltip(sText,oEvent.target,-20,{bXLimit:true,bYLimit:true});
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.unloadThis();
            break;
         case this._btnPreviousDeck:
            this.changeDeck(-1);
            break;
         case this._btnNextDeck:
            this.changeDeck(1);
            break;
         case this._btnReset:
            this.resetFilters();
            break;
         default:
            if(oEvent.target._name.substr(0,4) == "_ctr")
            {
               // Lâcher un sort sur une case y fait aussi un clic
               if(oEvent.target.contentData != undefined && !(getTimer() - this._nDropTime < DROP_DELAY))
               {
                  this.showSheet(oEvent.target.contentData,true);
               }
            }
            else
            {
               this.chooseFilter(oEvent.target._name);
            }
      }
   }
   function change(oEvent)
   {
      if(oEvent.target != this._tiDeckName)
      {
         this.refreshList();
         return undefined;
      }
      _global.clearInterval(this["_nRenameInterval"]);
      var oDecks = this.api.datacenter.Player.SpellDecks;
      // Afficher un autre deck change aussi le champ : ce n'est pas un nouveau nom
      if(this._tiDeckName.text == oDecks.getName(oDecks.current))
      {
         delete this._sDeckName;
         return undefined;
      }
      this._sDeckName = this._tiDeckName.text;
      this["_nRenameInterval"] = _global.setInterval(this,"sendDeckName",RENAME_DELAY);
   }
   function onMouseDown()
   {
      this._nPressX = this._xmouse;
   }
   // La carte pressée : le glissement n'est annoncé qu'une fois la souris sortie de la ligne
   function getPressedEntry(oPair)
   {
      return this._nPressX < LIST_X + dofus.graphics.gapi.ui.spellscollection.SpellsCollectionItem.CARD_STEP ? oPair.left : oPair.right;
   }
   function itemSelected(oEvent)
   {
      var oEntry = this.getPressedEntry(oEvent.row.item);
      if(oEntry != undefined)
      {
         this.showSheet(oEntry.owned == undefined ? oEntry.spell : oEntry.owned);
      }
   }
   function itemDrag(oEvent)
   {
      var oEntry = this.getPressedEntry(oEvent.row.item);
      if(oEntry == undefined)
      {
         return undefined;
      }
      if(oEntry.owned == undefined)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_ACTION_IMPOSSIBLE_SPELL_NOT_OWNED"),"ERROR_CHAT");
         return undefined;
      }
      this.drag({target:{contentData:oEntry.owned}});
   }
   function drag(oEvent)
   {
      // Un sort passif agit seul : il ne se place pas
      if(oEvent.target.contentData != undefined && !oEvent.target.contentData.isPassive)
      {
         this.gapi.removeCursor();
         this.gapi.setCursor(oEvent.target.contentData);
      }
   }
   function drop(oEvent)
   {
      var oSpell = this.gapi.getCursor();
      if(oSpell instanceof dofus.datacenter.Spell)
      {
         this._nDropTime = getTimer();
         this.gapi.removeCursor();
         this.api.network.Season.moveSpell(oSpell.ID,Number(oEvent.target._name.substr(8)));
      }
   }
   // Clic droit sur une case du deck (RightClick) : la vider
   function onRightClick(cContainer)
   {
      if(cContainer._name.substr(0,8) != "_ctrDeck" || cContainer._parent != this || cContainer.contentData == undefined)
      {
         return false;
      }
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(cContainer.contentData.name);
      oMenu.addItem(this.api.lang.getText("TR2_REMOVE_SPELL_FROM_DECK"),this.api.network.Season,this.api.network.Season.removeSpell,[cContainer.contentData.position],cContainer.contentData.category != CLASS_CATEGORY);
      oMenu.show(_root._xmouse,_root._ymouse,true);
      return true;
   }
}
