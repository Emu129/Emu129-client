// Onglet Stats : amour, maturité, endurance et sérénité, avec leurs nombres et leurs couleurs (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.mountviewer.MountViewerStats extends dofus.graphics.gapi.controls.mountviewer.MountTab
{
   var _lblAgressivity;
   var _lblLove;
   var _lblLoveValue;
   var _lblMaturity;
   var _lblMaturityValue;
   var _lblSerenity;
   var _lblSerenityValue;
   var _lblStamina;
   var _lblStaminaValue;
   var _ldrAgressivity;
   var _ldrLove;
   var _ldrLove2;
   var _ldrMaturity;
   var _ldrMaturity2;
   var _ldrSerenity;
   var _ldrStamina;
   var _ldrStamina2;
   var _pbLove;
   var _pbMaturity;
   var _pbSerenity;
   var _pbStamina;
   static var ZONE_COUNT = 3;
   static var MATURITY_ICON = "95.swf";
   static var STAMINA_ICON = "96.swf";
   static var LOVE_ICON = "97.swf";
   static var SERENITY_ICON = "98.swf";
   static var AGRESSIVITY_ICON = "99.swf";
   function MountViewerStats()
   {
      super();
   }
   function addListeners()
   {
      var aLabels = [this._lblMaturity,this._lblStamina,this._lblLove];
      var aHovers = aLabels.concat([this._pbMaturity,this._pbStamina,this._pbLove,this._pbSerenity]);
      var i = 0;
      while(i < aHovers.length)
      {
         aHovers[i].addEventListener("over",this);
         aHovers[i].addEventListener("out",this);
         i = i + 1;
      }
      i = 0;
      while(i < aLabels.length)
      {
         aLabels[i].enableOverEvents = true;
         i = i + 1;
      }
      i = 1;
      while(i <= ZONE_COUNT)
      {
         this.addZone(this["_mcZone" + i],"MOUNT_VIEWER_TOOLTIP_ZONE" + i);
         i = i + 1;
      }
   }
   // Zone de la barre de sérénité, éclairée et expliquée au survol
   function addZone(mcZone, sTextKey)
   {
      var ref = this;
      mcZone._alpha = 0;
      mcZone.onRollOver = function()
      {
         this._alpha = 100;
         ref.api.ui.showTooltip(ref.api.lang.getText(sTextKey),this,-20);
      };
      mcZone.onRollOut = function()
      {
         this._alpha = 0;
         ref.api.ui.hideTooltip();
      };
   }
   function initTexts()
   {
      this._lblAgressivity.text = this.api.lang.getText("AGRESSIVITY");
      this._lblSerenity.text = this.api.lang.getText("SERENITY");
      this._lblMaturity.text = this.api.lang.getText("MATURITY");
      this._lblStamina.text = this.api.lang.getText("STAMINA");
      this._lblLove.text = this.api.lang.getText("LOVE");
      var sPath = dofus.Constants.SMILEYS_ICONS_PATH;
      this._ldrSerenity.contentPath = sPath + SERENITY_ICON;
      this._ldrAgressivity.contentPath = sPath + AGRESSIVITY_ICON;
      this._ldrLove.contentPath = sPath + LOVE_ICON;
      this._ldrLove2.contentPath = sPath + LOVE_ICON;
      this._ldrStamina.contentPath = sPath + STAMINA_ICON;
      this._ldrStamina2.contentPath = sPath + STAMINA_ICON;
      this._ldrMaturity.contentPath = sPath + MATURITY_ICON;
      this._ldrMaturity2.contentPath = sPath + MATURITY_ICON;
   }
   function refresh()
   {
      var nReady = dofus.datacenter.Mount.READY_THRESHOLD;
      var nNeutral = dofus.datacenter.Mount.SERENITY_NEUTRAL_RANGE;
      this.showStat(this._pbLove,this._lblLoveValue,0,this._oMount.love,this._oMount.loveMax,nReady);
      this.showStat(this._pbStamina,this._lblStaminaValue,0,this._oMount.stamina,this._oMount.staminaMax,nReady);
      this.showStat(this._pbMaturity,this._lblMaturityValue,0,this._oMount.maturity,this._oMount.maturityMax,this._oMount.maturityMax);
      this.showStat(this._pbSerenity,this._lblSerenityValue,this._oMount.serenityMin,this._oMount.serenity,this._oMount.serenityMax,nNeutral,- nNeutral);
   }
   function showStat(pbBar, lblValue, nMin, nValue, nMax, nHigh, nLow)
   {
      pbBar.minimum = nMin;
      pbBar.maximum = nMax;
      pbBar.value = nValue;
      pbBar.styleName = dofus.graphics.gapi.controls.MountViewer.getBarStyle(nValue,nHigh,nLow);
      lblValue.text = this.format(nValue);
   }
   function over(oEvent)
   {
      var sText;
      switch(oEvent.target)
      {
         case this._lblMaturity:
            sText = this.api.lang.getText("MOUNT_VIEWER_TOOLTIP_MATURITY");
            break;
         case this._lblStamina:
            sText = this.api.lang.getText("MOUNT_VIEWER_TOOLTIP_STAMINA");
            break;
         case this._lblLove:
            sText = this.api.lang.getText("MOUNT_VIEWER_TOOLTIP_LOVE");
            break;
         case this._pbMaturity:
            sText = this.format(this._oMount.maturity) + " / " + this.format(this._oMount.maturityMax);
            break;
         case this._pbStamina:
            sText = this.format(this._oMount.stamina) + " / " + this.format(this._oMount.staminaMax);
            break;
         case this._pbLove:
            sText = this.format(this._oMount.love) + " / " + this.format(this._oMount.loveMax);
            break;
         case this._pbSerenity:
            sText = this.format(this._oMount.serenityMin) + " / " + this.format(this._oMount.serenity) + " / " + this.format(this._oMount.serenityMax);
            break;
         default:
            return undefined;
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
}
