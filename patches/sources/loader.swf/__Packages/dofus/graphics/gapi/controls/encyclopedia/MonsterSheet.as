// Fiche d'un monstre de l'encyclopédie (EMU129-147) : ses grades, ses sorts et ses butins, tels que le serveur s'en sert
class dofus.graphics.gapi.controls.encyclopedia.MonsterSheet extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var addToQueue;
   var _bgh;
   var _btnArchmonster;
   var _btnClose;
   var _btnMap;
   var _cgDrops;
   var _lblAP;
   var _lblAPValue;
   var _lblCharacteristics;
   var _lblFamily;
   var _lblInitiative;
   var _lblInitiativeValue;
   var _lblLP;
   var _lblLPValue;
   var _lblMP;
   var _lblMPValue;
   var _lblName;
   var _lblResistances;
   var _lblSpells;
   var _ldrSprite;
   var _lstSpells;
   var _mcBackground;
   var _mcButtons;
   var _mcGradesButtonsPlacer;
   var _mcTitleBackground;
   var _nMonsterID;
   var _aGrades;
   var _nCurrentGrade;
   // Ligne de la grille d'où vient la fiche
   var _oData;
   static var CLASS_NAME = "EncyclopediaMonsterSheet";
   // Au-delà, les boutons de grade n'ont plus la place pour « Niv. »
   static var MAX_FULL_LABELS = 6;
   static var BUTTONS_DEPTH = 500;
   static var RESISTANCES = [{name:"_lblNeutral",text:"FULL_STATS_ID32",colored:true},{name:"_lblEarth",text:"FULL_STATS_ID36",colored:true},{name:"_lblFire",text:"FULL_STATS_ID48",colored:true},{name:"_lblWater",text:"FULL_STATS_ID40",colored:true},{name:"_lblAir",text:"FULL_STATS_ID44",colored:true},{name:"_lblDodgeAP",text:"FULL_STATS_ID29",colored:false},{name:"_lblDodgeMP",text:"FULL_STATS_ID30",colored:false}];
   function MonsterSheet()
   {
      super();
   }
   function get isInWindow()
   {
      return this._oData == undefined;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      if(!this.isInWindow)
      {
         this._nMonsterID = this._oData.id;
      }
      this._bgh._visible = !this.isInWindow;
      this._btnClose._visible = !this.isInWindow;
      this._mcTitleBackground._visible = !this.isInWindow;
      this._mcBackground._visible = !this.isInWindow;
      // Nos données ne disent pas de quel monstre un archi-monstre est la version
      this._btnArchmonster._visible = false;
      this._btnMap._visible = false;
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initTexts()
   {
      this._lblCharacteristics.text = this.api.lang.getText("CHARACTERISTICS");
      this._lblLP.text = this.api.lang.getText("LIFEPOINTS");
      this._lblAP.text = this.api.lang.getText("ACTIONPOINTS");
      this._lblMP.text = this.api.lang.getText("MOVEPOINTS");
      this._lblInitiative.text = this.api.lang.getText("INITIATIVE");
      this._lblResistances.text = this.api.lang.getText("RESISTANCES");
      this._lblSpells.text = this.api.lang.getText("BANNER_TAB_SPELLS");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnMap.addEventListener("click",this);
      this._btnMap.addEventListener("over",this);
      this._btnMap.addEventListener("out",this);
      this._cgDrops.addEventListener("overItem",this);
      this._cgDrops.addEventListener("outItem",this);
      this._cgDrops.addEventListener("selectItem",this);
      this._cgDrops.addEventListener("scroll",this);
      var i = 0;
      while(i < RESISTANCES.length)
      {
         var lblResistance = this[RESISTANCES[i].name];
         lblResistance.enableOverEvents = true;
         lblResistance.addEventListener("over",this);
         lblResistance.addEventListener("out",this);
         i = i + 1;
      }
   }
   function initData()
   {
      var oText = this.api.lang.getMonstersText(this._nMonsterID);
      this._lblName.text = oText.n;
      this._lblFamily.text = this.api.lang.getText("MONSTER_FAMILY") + " : " + this.api.lang.getMonstersRaceText(oText.b).n;
      this._ldrSprite.gfxID = oText.g;
      this._btnMap._visible = this.getMapSpots().length > 0;
      this._cgDrops.dataProvider = this.toExtendedArray(dofus.utils.BestiaryData.getDrops(this._nMonsterID));
      this.decorateDrops();
      this.initGrades();
   }
   function toExtendedArray(aValues)
   {
      var eaValues = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < aValues.length)
      {
         eaValues.push(aValues[i]);
         i = i + 1;
      }
      return eaValues;
   }
   // Un bouton par grade ; deux grades identiques n'en ont qu'un
   function initGrades()
   {
      var aAllGrades = dofus.utils.BestiaryData.getGrades(this._nMonsterID);
      this._aGrades = [];
      var i = 0;
      while(i < aAllGrades.length)
      {
         if(i == 0 || aAllGrades[i].key != aAllGrades[i - 1].key)
         {
            this._aGrades.push(aAllGrades[i]);
         }
         i = i + 1;
      }
      this._mcButtons.removeMovieClip();
      this.createEmptyMovieClip("_mcButtons",BUTTONS_DEPTH);
      var sLabel = this.api.lang.getText(this._aGrades.length <= MAX_FULL_LABELS ? "LEVEL_SMALL" : "LEVEL_VERY_SMALL");
      var nWidth = this._mcGradesButtonsPlacer._width / this._aGrades.length;
      i = 0;
      while(i < this._aGrades.length)
      {
         this._mcButtons.attachMovie("Button","_btnGrade" + i,i,{_x:this._mcGradesButtonsPlacer._x + i * nWidth,_y:this._mcGradesButtonsPlacer._y,backgroundDown:"ButtonTabDown",backgroundUp:"ButtonTabUp",toggle:true,selected:true,styleName:"MiddleBrownTabButton",label:sLabel + " " + this._aGrades[i].level});
         var btnGrade = this._mcButtons["_btnGrade" + i];
         btnGrade.setSize(nWidth,this._mcGradesButtonsPlacer._height);
         btnGrade.addEventListener("click",this);
         i = i + 1;
      }
      this.selectGrade(0);
   }
   function selectGrade(nIndex)
   {
      this._nCurrentGrade = nIndex;
      var i = 0;
      while(i < this._aGrades.length)
      {
         this._mcButtons["_btnGrade" + i].selected = i != nIndex;
         this._mcButtons["_btnGrade" + i].enabled = i != nIndex;
         i = i + 1;
      }
      var oGrade = this._aGrades[nIndex];
      this._lblLPValue.text = String(oGrade.life);
      this._lblAPValue.text = String(oGrade.actionPoints);
      this._lblMPValue.text = String(oGrade.movementPoints);
      this._lblInitiativeValue.text = String(oGrade.initiative);
      i = 0;
      while(i < RESISTANCES.length)
      {
         var lblResistance = this[RESISTANCES[i].name];
         var nValue = oGrade.resistances[i];
         if(RESISTANCES[i].colored)
         {
            lblResistance.styleName = (nValue == 0 ? "Brown" : (nValue > 0 ? "Green" : "DarkRed")) + "LeftExtraSmallLabel";
         }
         lblResistance.text = nValue + "%";
         i = i + 1;
      }
      this._lstSpells.dataProvider = this.toExtendedArray(dofus.utils.BestiaryData.getSpells(this._nMonsterID,oGrade.grade));
   }
   function decorateDrops()
   {
      var i = 0;
      while(this._cgDrops.getContainer(i) != undefined)
      {
         var ctrDrop = this._cgDrops.getContainer(i);
         if(ctrDrop.contentData != undefined)
         {
            dofus.graphics.gapi.controls.encyclopedia.LootFrame.decorate(ctrDrop);
         }
         else
         {
            dofus.graphics.gapi.controls.encyclopedia.LootFrame.showAddedMark(ctrDrop,false);
         }
         i = i + 1;
      }
   }
   // Cases de la carte du monde où l'on trouve ce monstre : {x, y, superArea}
   function getMapSpots()
   {
      var aSpots = [];
      var aSubareas = dofus.utils.BestiaryData.getSpawnSubareas(this._nMonsterID);
      var i = 0;
      while(i < aSubareas.length)
      {
         var aMaps = this.api.kernel.AreasManager.getMapsOfSubArea(aSubareas[i]);
         var j = 0;
         while(j < aMaps.length)
         {
            aSpots.push({x:aMaps[j].x,y:aMaps[j].y,superArea:this.getSuperArea(aSubareas[i])});
            j = j + 1;
         }
         i = i + 1;
      }
      var aFixedMaps = dofus.utils.BestiaryData.getFixedMaps(this._nMonsterID);
      i = 0;
      while(i < aFixedMaps.length)
      {
         var oMap = this.api.lang.getMapText(aFixedMaps[i]);
         if(oMap != undefined)
         {
            aSpots.push({x:oMap.x,y:oMap.y,superArea:this.getSuperArea(oMap.sa)});
         }
         i = i + 1;
      }
      return aSpots;
   }
   function getSuperArea(nSubareaID)
   {
      return Number(this.api.lang.getMapAreaText(this.api.lang.getMapSubAreaText(nSubareaID).a).sua);
   }
   // La carte s'ouvre sur le monde du joueur s'il a ce monstre, sinon sur le premier qui l'a
   function showOnMap()
   {
      var aSpots = this.getMapSpots();
      var nSuperArea = this.api.datacenter.Map.superarea;
      var bHere = false;
      var i = 0;
      while(i < aSpots.length)
      {
         bHere = bHere || aSpots[i].superArea == nSuperArea;
         i = i + 1;
      }
      if(!bHere)
      {
         nSuperArea = aSpots[0].superArea;
      }
      var oKnown = {};
      var aShown = [];
      i = 0;
      while(i < aSpots.length)
      {
         var sKey = aSpots[i].x + "_" + aSpots[i].y;
         if(aSpots[i].superArea == nSuperArea && oKnown[sKey] == undefined)
         {
            oKnown[sKey] = true;
            aShown.push(aSpots[i]);
         }
         i = i + 1;
      }
      var oParams = {_aHighlightedMaps:aShown,_nHighlightedSuperArea:nSuperArea};
      if(!bHere)
      {
         oParams._oInitialPosition = aShown[0];
      }
      this.api.ui.loadUIComponent("MapExplorer","MapExplorer",oParams,{bForceLoad:true});
   }
   function close()
   {
      this.api.ui.hideTooltip();
      this.removeMovieClip();
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.close();
            return;
         case this._btnMap:
            this.showOnMap();
            return;
         default:
            this.selectGrade(Number(oEvent.target._name.substr("_btnGrade".length)));
            return;
      }
   }
   function over(oEvent)
   {
      if(oEvent.target == this._btnMap)
      {
         this.api.ui.showTooltip(this.api.lang.getText("DISPLAY_MONSTER_AREA_ON_MAP"),this._btnMap,-20);
         return undefined;
      }
      var i = 0;
      while(i < RESISTANCES.length)
      {
         if(oEvent.target._name == RESISTANCES[i].name)
         {
            this.api.ui.showTooltip(this.api.lang.getText(RESISTANCES[i].text),oEvent.target,-20);
         }
         i = i + 1;
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function scroll(oEvent)
   {
      this.decorateDrops();
   }
   function overItem(oEvent)
   {
      var oDrop = oEvent.target.contentData;
      oDrop.showDetailedTooltip(oEvent.target,oDrop.getInfosText());
   }
   function outItem(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function selectItem(oEvent)
   {
      dofus.graphics.gapi.controls.encyclopedia.LootFrame.click(this.api,oEvent.target.contentData);
   }
}
