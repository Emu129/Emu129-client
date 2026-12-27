// Fiche d'une monture : apparence, énergie, expérience, fatigue et reproductions, puis quatre onglets
// (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.MountViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnAncestors;
   var _btnEnergy;
   var _btnPregnant;
   var _btnReproductions;
   var _btnTabCapacities;
   var _btnTabEffects;
   var _btnTabGeneral;
   var _btnTabStats;
   var _btnTired;
   var _btnXP;
   var _lblEnergy;
   var _lblLevel;
   var _lblModelValue;
   var _lblPregnant;
   var _lblTired;
   var _lblXP;
   var _ldrEnergy;
   var _ldrSprite;
   var _mcPlacer;
   var _mcTab;
   var _oMount;
   var _pbEnergy;
   var _pbReproductions;
   var _pbTired;
   var _pbXP;
   var _sCurrentTab = "General";
   static var CLASS_NAME = "MountViewer";
   static var TABS = ["General","Stats","Capacities","Effects"];
   static var ENERGY_ICON = "94.swf";
   static var STATE_X = 90;
   static var PREGNANT_X = 105;
   static var UNLIMITED = -1;
   function MountViewer()
   {
      super();
   }
   function set mount(oMount)
   {
      this._oMount = oMount;
      if(this.initialized)
      {
         this.refresh();
      }
   }
   function get mount()
   {
      return this._oMount;
   }
   function get currentTab()
   {
      return this._sCurrentTab;
   }
   function set currentTab(sTab)
   {
      if(sTab == undefined)
      {
         return;
      }
      if(this.initialized)
      {
         this.openTab(sTab);
      }
      else
      {
         this._sCurrentTab = sTab;
      }
   }
   // Verte quand la valeur est atteinte, rouge quand elle est trop basse
   static function getBarStyle(nValue, nHigh, nLow)
   {
      if(nHigh != undefined && nValue >= nHigh)
      {
         return "GreenProgressBar";
      }
      if(nLow != undefined && nValue < nLow)
      {
         return "RedProgressBar";
      }
      return "BrownProgressBar";
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.refresh});
      this.addToQueue({object:this,method:this.openCurrentTab});
   }
   function addListeners()
   {
      var i = 0;
      while(i < TABS.length)
      {
         this["_btnTab" + TABS[i]].addEventListener("click",this);
         i = i + 1;
      }
      this._btnAncestors.addEventListener("click",this);
      var aHovers = [this._btnAncestors,this._btnPregnant,this._lblPregnant,this._btnXP,this._btnEnergy,this._btnTired,this._btnReproductions];
      i = 0;
      while(i < aHovers.length)
      {
         aHovers[i].addEventListener("over",this);
         aHovers[i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function initTexts()
   {
      this._lblXP.text = this.api.lang.getText("EXPERIMENT");
      this._lblEnergy.text = this.api.lang.getText("ENERGY");
      this._lblTired.text = this.api.lang.getText("TIRE");
      this._btnTabGeneral.label = this.api.lang.getText("OPTIONS_GENERAL");
      this._btnTabStats.label = this.api.lang.getText("STATS");
      this._btnTabCapacities.label = this.api.lang.getText("CAPACITIES");
      this._btnTabEffects.label = this.api.lang.getText("EFFECTS");
      this._ldrEnergy.contentPath = dofus.Constants.SMILEYS_ICONS_PATH + ENERGY_ICON;
   }
   function openCurrentTab()
   {
      this.openTab(this._sCurrentTab);
   }
   function openTab(sTab)
   {
      this._sCurrentTab = sTab;
      var i = 0;
      while(i < TABS.length)
      {
         var btnTab = this["_btnTab" + TABS[i]];
         btnTab.selected = TABS[i] != sTab;
         btnTab.enabled = TABS[i] != sTab;
         i = i + 1;
      }
      this._mcTab.removeMovieClip();
      this.attachMovie("MountViewer" + sTab,"_mcTab",this.getNextHighestDepth(),{_x:this._mcPlacer._x,_y:this._mcPlacer._y,mount:this._oMount});
   }
   function refresh()
   {
      var oMount = this._oMount;
      if(oMount == undefined)
      {
         return undefined;
      }
      this._mcTab.mount = oMount;
      this._ldrSprite.colors = [oMount.color1,oMount.color2,oMount.color3];
      this._ldrSprite.gfxID = oMount.gfxID;
      this._lblModelValue.text = oMount.modelName;
      this._lblLevel.text = this.api.lang.getText("LEVEL") + " " + oMount.level;
      this.setBar(this._pbXP,oMount.xpMin,oMount.xp,oMount.xpMax);
      this.setBar(this._pbEnergy,0,oMount.energy,oMount.energyMax);
      this._pbEnergy.styleName = getBarStyle(oMount.energy,oMount.energyMax);
      this.setBar(this._pbTired,0,oMount.tired,oMount.tiredMax);
      var bLimited = oMount.reprodMax > UNLIMITED;
      this.setBar(this._pbReproductions,0,!bLimited ? 0 : oMount.reprod,!bLimited ? 0 : oMount.reprodMax);
      this.showState();
   }
   function setBar(pbBar, nMin, nValue, nMax)
   {
      pbBar.minimum = nMin;
      pbBar.maximum = nMax;
      pbBar.value = nValue;
   }
   // Fécondée, féconde, stérile, castrée, ou seulement le nombre de reproductions
   function showState()
   {
      var oMount = this._oMount;
      var bPregnant = oMount.fecondation > 0;
      var bCastrated = oMount.reprod == -1;
      var sText;
      var sStyle = "RedLeftMediumBoldLabel";
      if(bPregnant)
      {
         sText = this.api.lang.getText("PREGNANT_SINCE_SMALL",[oMount.fecondation]);
      }
      else if(oMount.fecondable)
      {
         sText = this.api.lang.getText("FECONDABLE");
         sStyle = "GreenLeftMediumBoldLabel";
      }
      else if(bCastrated)
      {
         sText = this.api.lang.getText("CASTRATED");
      }
      else if(oMount.reprod >= oMount.reprodMax)
      {
         sText = this.api.lang.getText("STERILE");
      }
      else
      {
         sText = this.api.lang.getText("REPRODUCTIONS");
         sStyle = "BrownLeftMediumBoldLabel";
      }
      this._btnPregnant._visible = bPregnant;
      this._btnPregnant.icon = !bPregnant ? "" : "Oeuf";
      this._lblPregnant.enableOverEvents = bPregnant;
      this._lblPregnant._x = !bPregnant ? STATE_X : PREGNANT_X;
      this._lblPregnant.styleName = sStyle;
      this._lblPregnant.text = sText;
      this._btnReproductions._visible = !bCastrated;
      this._pbReproductions._visible = !bCastrated;
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnAncestors)
      {
         this.api.ui.loadUIComponent("MountAncestorsViewer","MountAncestorsViewer",{mount:this._oMount});
         return undefined;
      }
      this.openTab(oEvent.target._name.substr("_btnTab".length));
   }
   function describe(nValue, nMax)
   {
      return this._oMount.format(nValue) + " / " + this._oMount.format(nMax);
   }
   function describeWithPercent(nMin, nValue, nMax)
   {
      var nPercent = nMax <= nMin ? 0 : Math.round(100 * (nValue - nMin) / (nMax - nMin));
      return this.describe(nValue,nMax) + " (" + nPercent + "%)";
   }
   function over(oEvent)
   {
      var oMount = this._oMount;
      var sText;
      switch(oEvent.target)
      {
         case this._btnAncestors:
            sText = this.api.lang.getText("MOUNT_ANCESTORS");
            break;
         case this._btnPregnant:
         case this._lblPregnant:
            sText = ank.utils.PatternDecoder.combine(this.api.lang.getText("PREGNANT_SINCE",[oMount.fecondation]),null,oMount.fecondation < 2);
            break;
         case this._btnXP:
            sText = this.describeWithPercent(oMount.xpMin,oMount.xp,oMount.xpMax);
            break;
         case this._btnEnergy:
            sText = this.describeWithPercent(0,oMount.energy,oMount.energyMax);
            break;
         case this._btnTired:
            sText = this.describe(oMount.tired,oMount.tiredMax);
            break;
         case this._btnReproductions:
            sText = this.api.lang.getText("REPRODUCTIONS") + " : " + (oMount.reprodMax > UNLIMITED ? this.describe(oMount.reprod,oMount.reprodMax) : this.api.lang.getText("UNLIMITED_WORD"));
            break;
         default:
            return undefined;
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
