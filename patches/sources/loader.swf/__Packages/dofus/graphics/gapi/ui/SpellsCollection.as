// Collection de sorts de la saison Parchomancie (EMU129-300), d'après le comportement de Dofus Retro : les sorts de la
// classe et le deck à gauche, tous les sorts de parchemins et leurs filtres à droite. Le client 1.29 n'a pas les dessins
// de cette fenêtre : elle est montée ici, avec les contrôles et les styles des autres.
class dofus.graphics.gapi.ui.SpellsCollection extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aSpells;
   var _btnClose;
   var _btnNextDeck;
   var _btnPreviousDeck;
   var _btnReset;
   var _dgSpells;
   var _lblCount;
   var _nOrigin;
   var _nOwned;
   var _nType;
   var _nDropTime;
   var _sDeckName;
   var _sfiSearch;
   var _ssSheet;
   var _tiDeckName;
   var _tiLevelFrom;
   var _tiLevelTo;
   var _tiSearch;
   var _winBackground;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   var unloadThis;
   static var CLASS_NAME = "SpellsCollection";
   // Catégories, types et origines des sorts, numérotés comme dans Dofus Retro
   static var CLASS_CATEGORY = 10;
   static var TYPES = [{id:3,icon:"IconFire"},{id:1,icon:"IconWater"},{id:4,icon:"IconEarth"},{id:2,icon:"IconAir"},{id:6,icon:"IconAllElementsBonus"},{id:7,icon:"FinalDamageInflicted"}];
   static var OWNED = 1;
   static var MISSING = 2;
   static var FILTERS = [{name:"_btnOwned",icon:"Eye",owned:1,text:"TR2_SPELLS_COLLECTION_UI_FILTER_1"},{name:"_btnMissing",icon:"NoEye",owned:2,text:"TR2_SPELLS_COLLECTION_UI_FILTER_2"},{name:"_btnDropped",icon:"DeadHead",origin:1,text:"TR2_SPELLS_COLLECTION_UI_FILTER_3"},{name:"_btnUnknown",icon:"QuestionMark",origin:3,text:"TR2_SPELLS_COLLECTION_UI_FILTER_5"}];
   static var MAX_LEVEL = 200;
   static var MAX_NAME_LENGTH = 20;
   // Le nom part une fois le joueur arrêté d'écrire
   static var RENAME_DELAY = 800;
   static var DROP_DELAY = 700;
   static var LEFT = 44;
   static var LEFT_WIDTH = 252;
   static var RIGHT = 310;
   static var RIGHT_WIDTH = 376;
   static var ICON_MARGIN = 8;
   static var SLOT_SIZE = 32;
   static var SLOT_STEP = 36;
   static var SLOTS_IN_ROW = 7;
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
      this._nOwned = 0;
      this._nOrigin = 0;
      this._nType = 0;
      this._aSpells = this.getSeasonSpells();
      this.attachMovie("Window","_winBackground",this.getNextHighestDepth(),{_x:30,_y:10,styleName:"LightBrownPanelWindow",contentPath:"none",centerScreen:false,interceptMouseEvent:true});
      this._winBackground.setSize(682,408);
      this.createButton("_btnClose",688,14,16,16,{backgroundDown:"ButtonCloseDown",backgroundUp:"ButtonCloseUp"});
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
      var mcField = this.createEmptyMovieClip(sName + "Background",this.getNextHighestDepth());
      this.drawRoundRect(mcField,nX,nY,nWidth,20,5,16777215,100);
      this.attachMovie("TextInput",sName,this.getNextHighestDepth(),{_x:nX + 3,_y:nY + 1,styleName:"BrownLeftSmallLabel",maxChars:nMaxChars,restrict:sRestrict});
      this[sName].setSize(nWidth - 6,19);
      return this[sName];
   }
   function createSlot(sName, nX, nY, bDraggable)
   {
      this.attachMovie("Container",sName,this.getNextHighestDepth(),{_x:nX,_y:nY,backgroundRenderer:"UI_SpellsContainerBackground",borderRenderer:"UI_SpellsContainerBorder",highlightRenderer:"UI_SpellsContainerHighLight",dragAndDrop:bDraggable,styleName:"none",margin:2,enabled:true});
      this[sName].setSize(SLOT_SIZE,SLOT_SIZE);
      this.listenTo(this[sName]);
      return this[sName];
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
      this.createLabel("_lblClass",LEFT,40,LEFT_WIDTH,18,"BrownLeftMediumBoldLabel");
      var i = 0;
      while(i < 5)
      {
         this.createSlot("_ctrClass" + i,LEFT + i * SLOT_STEP + (i == 4 ? 14 : 0),60,i < 4);
         this["_ctrClass" + i].addEventListener("drag",this);
         i = i + 1;
      }
      this.createLabel("_lblClassHelp",LEFT,96,LEFT_WIDTH,30,"BrownLeftExtraSmallLabel",true);
   }
   function createDeck()
   {
      this.createLabel("_lblDeck",LEFT,132,LEFT_WIDTH,18,"BrownLeftMediumBoldLabel");
      this.createButton("_btnPreviousDeck",LEFT,152,20,20,{backgroundDown:"ButtonNormalDown",backgroundUp:"ButtonNormalUp",label:"<"});
      this.createInput("_tiDeckName",LEFT + 26,152,LEFT_WIDTH - 52,MAX_NAME_LENGTH);
      this.createButton("_btnNextDeck",LEFT + LEFT_WIDTH - 20,152,20,20,{backgroundDown:"ButtonNormalDown",backgroundUp:"ButtonNormalUp",label:">"});
      var i = 0;
      while(i < dofus.managers.SpellDecksManager.CAPACITY)
      {
         var ctr = this.createSlot("_ctrDeck" + (i + 1),LEFT + i % SLOTS_IN_ROW * SLOT_STEP,180 + Math.floor(i / SLOTS_IN_ROW) * SLOT_STEP,true);
         ctr.addEventListener("drag",this);
         ctr.addEventListener("drop",this);
         i = i + 1;
      }
      this.createLabel("_lblDeckHelp",LEFT,254,LEFT_WIDTH,44,"BrownLeftExtraSmallLabel",true);
   }
   // Un bouton par type de sort : il dit combien le joueur en connaît, et les montre seuls
   function createProgress()
   {
      this.createLabel("_lblProgress",LEFT,304,LEFT_WIDTH,18,"BrownLeftMediumBoldLabel");
      var i = 0;
      while(i < TYPES.length)
      {
         var nX = LEFT + i % 3 * 84;
         var nY = 326 + Math.floor(i / 3) * 34;
         this.createToggle("_btnType" + TYPES[i].id,nX,nY,28,TYPES[i].icon);
         this.createLabel("_lblType" + TYPES[i].id,nX + 32,nY + 5,50,18,"BrownLeftSmallLabel");
         i = i + 1;
      }
   }
   function createToggle(sName, nX, nY, nSize, sIcon)
   {
      var btn = dofus.graphics.gapi.controls.inventory.FilterButton.create(this,sName,nX,nY,sIcon,nSize);
      this.listenTo(btn);
      this.addToQueue({object:this,method:this.fitIcon,params:[btn]});
      return btn;
   }
   // Les icônes viennent de fenêtres différentes : chacune est ramenée à la taille de son bouton, et centrée
   function fitIcon(btn)
   {
      var mcIcon = btn.iconClip;
      var oBounds = mcIcon.getBounds(mcIcon);
      var nScale = (btn.width - ICON_MARGIN) / Math.max(oBounds.xMax - oBounds.xMin,oBounds.yMax - oBounds.yMin);
      mcIcon._xscale = mcIcon._yscale = nScale * 100;
      mcIcon._x = btn.width / 2 - (oBounds.xMin + oBounds.xMax) / 2 * nScale;
      mcIcon._y = btn.height / 2 - (oBounds.yMin + oBounds.yMax) / 2 * nScale;
   }
   function createFilters()
   {
      this.createLabel("_lblSpells",RIGHT,40,RIGHT_WIDTH,18,"BrownLeftMediumBoldLabel");
      this.createLabel("_lblCount",RIGHT,40,RIGHT_WIDTH,18,"BrownRightMediumBoldLabel");
      this.createInput("_tiSearch",RIGHT,62,110,30);
      this._sfiSearch = new dofus.graphics.gapi.controls.SearchField(this,this.api,this._tiSearch,1,"SEARCH");
      this.createLabel("_lblLevelFrom",RIGHT + 114,64,52,18,"BrownRightSmallLabel");
      this.createInput("_tiLevelFrom",RIGHT + 168,62,30,3,"0-9");
      this.createLabel("_lblLevelTo",RIGHT + 198,64,16,18,"BrownCenterSmallLabel");
      this.createInput("_tiLevelTo",RIGHT + 214,62,30,3,"0-9");
      var i = 0;
      while(i < FILTERS.length)
      {
         this.createToggle(FILTERS[i].name,RIGHT + 252 + i * 24,62,20,FILTERS[i].icon);
         i = i + 1;
      }
      this.createButton("_btnReset",RIGHT + RIGHT_WIDTH - 22,62,20,20,{backgroundDown:"ButtonNormalDown",backgroundUp:"ButtonNormalUp",icon:"IconRollback"});
      this.addToQueue({object:this,method:this.fitIcon,params:[this._btnReset]});
   }
   function createList()
   {
      this.attachMovie("DataGrid","_dgSpells",this.getNextHighestDepth(),{_x:RIGHT,_y:88,cellRenderer:"SpellsCollectionItem",columnsProperties:["name","level"],columnsWidths:[200,160],rowHeight:30,titleHeight:20,styleName:"LightBrownDataGrid",multipleSelection:false});
      this._dgSpells.setSize(RIGHT_WIDTH,320);
      this.createLabel("_lblNothing",RIGHT,220,RIGHT_WIDTH,20,"BrownCenterSmallLabel");
      this["_lblNothing"]._visible = false;
   }
   function initTexts()
   {
      var oLang = this.api.lang;
      this._winBackground.title = oLang.getText("TR2_SPELLS_COLLECTION");
      this["_lblClass"].text = oLang.getText("CLASS_SPELLS");
      this["_lblClassHelp"].text = oLang.getText("TR2_HELP_BREED_SPELL_DESCRIPTION");
      this["_lblDeck"].text = oLang.getText("SPELLS_DECK");
      this["_lblDeckHelp"].text = oLang.getText("TR2_HELP_SPELLS_DECK");
      this["_lblProgress"].text = oLang.getText("TR2_COLLECTION_PROGRESS");
      this["_lblSpells"].text = oLang.getText("PARCHOMANCIA_SPELLS");
      this["_lblLevelFrom"].text = oLang.getText("LEVEL");
      this["_lblLevelTo"].text = "-";
      this["_lblNothing"].text = oLang.getText("TR2_SPELLS_COLLECTION_NO_SPELLS_FOUND");
      this._dgSpells.columnsNames = [oLang.getText("NAME_BIG"),oLang.getText("LEVEL")];
      this.resetLevels();
   }
   function addListeners()
   {
      this._sfiSearch.addListeners(true);
      this._tiLevelFrom.addEventListener("change",this);
      this._tiLevelTo.addEventListener("change",this);
      this._tiDeckName.addEventListener("change",this);
      this._dgSpells.addEventListener("itemSelected",this);
      this._dgSpells.addEventListener("itemDrag",this);
      this.api.datacenter.Player.Spells.addEventListener("modelChanged",this);
      this.api.datacenter.Player.SpellDecks.addEventListener("decksChanged",this);
   }
   function resetLevels()
   {
      this._tiLevelFrom.text = "1";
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
      aSpells.sortOn(["rarity","level","name"],[Array.NUMERIC,Array.NUMERIC,0]);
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
      var nOwned = 0;
      var i = 0;
      while(i < this._aSpells.length)
      {
         var nType = this._aSpells[i].spell.type;
         oTotal[nType] = (oTotal[nType] == undefined ? 0 : oTotal[nType]) + 1;
         if(this._aSpells[i].owned != undefined)
         {
            nOwned = nOwned + 1;
            oOwned[nType] = (oOwned[nType] == undefined ? 0 : oOwned[nType]) + 1;
         }
         i = i + 1;
      }
      i = 0;
      while(i < TYPES.length)
      {
         var nID = TYPES[i].id;
         this["_lblType" + nID].text = (oOwned[nID] == undefined ? 0 : oOwned[nID]) + " / " + (oTotal[nID] == undefined ? 0 : oTotal[nID]);
         i = i + 1;
      }
      this._lblCount.text = nOwned + " / " + this._aSpells.length;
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
            eaShown.push(oEntry);
         }
         i = i + 1;
      }
      this._dgSpells.dataProvider = eaShown;
      this["_lblNothing"]._visible = eaShown.length == 0;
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
         this["_btnType" + TYPES[i].id].selected = TYPES[i].id == this._nType;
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
   function showSheet(oSpell)
   {
      var bSame = this._ssSheet.spell.ID == oSpell.ID;
      this._ssSheet.removeMovieClip();
      delete this._ssSheet;
      if(oSpell != undefined && !bSame)
      {
         this.attachMovie("SpellSheet","_ssSheet",this.getNextHighestDepth(),{_x:LEFT - 8,_y:36});
         this._ssSheet.addEventListener("close",this);
         this._ssSheet.spell = oSpell;
      }
   }
   function close(oEvent)
   {
      this.showSheet(undefined);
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
         return this.api.lang.getText("TR2_SPELL_TYPE_" + sName.substr(8));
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
                  this.showSheet(oEvent.target.contentData);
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
   function itemSelected(oEvent)
   {
      var oEntry = oEvent.row.item;
      if(oEntry != undefined)
      {
         this.showSheet(oEntry.owned == undefined ? oEntry.spell : oEntry.owned);
      }
   }
   function itemDrag(oEvent)
   {
      var oEntry = oEvent.row.item;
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
