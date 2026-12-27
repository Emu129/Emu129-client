// Sort d'un monstre dans sa fiche (EMU129-147)
class dofus.graphics.gapi.controls.encyclopedia.SpellRow extends ank.gapi.core.UIBasicComponent
{
   var addToQueue;
   var _lblAP;
   var _lblLevel;
   var _lblName;
   var _lblRange;
   var _ldrAdjustableRange;
   var _ldrLineOfSight;
   var _ldrLineOnly;
   var _mcList;
   function SpellRow()
   {
      super();
   }
   function get api()
   {
      return _global.API;
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.showIcons(undefined);
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      var aIcons = [this._ldrAdjustableRange,this._ldrLineOfSight,this._ldrLineOnly];
      var i = 0;
      while(i < aIcons.length)
      {
         aIcons[i].addEventListener("over",this);
         aIcons[i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function showIcons(oSpell)
   {
      // Au contact, la ligne et la ligne de vue ne disent rien
      var bRanged = oSpell.rangeMax > 1 || oSpell.canBoostRange == true;
      this._ldrAdjustableRange._visible = oSpell.canBoostRange == true;
      this._ldrLineOfSight._visible = bRanged && oSpell.lineOfSight == false;
      this._ldrLineOnly._visible = bRanged && oSpell.lineOnly == true;
   }
   function setValue(bUsed, sSuggested, oSpell)
   {
      this.showIcons(bUsed ? oSpell : undefined);
      if(bUsed)
      {
         this._lblName.text = oSpell.name;
         this._lblLevel.text = this.api.lang.getText("LEVEL_SMALL") + " " + oSpell.level;
         this._lblRange.text = (oSpell.rangeMin == 0 ? "" : oSpell.rangeMin + "-") + oSpell.rangeMax + " " + this.api.lang.getText("RANGE");
         this._lblAP.text = oSpell.apCost + " " + this.api.lang.getText("AP");
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._lblLevel.text = "";
         this._lblRange.text = "";
         this._lblAP.text = "";
      }
   }
   function over(oEvent)
   {
      var sText = "LINE_ONLY";
      switch(oEvent.target)
      {
         case this._ldrAdjustableRange:
            sText = "RANGE_BOOST";
            break;
         case this._ldrLineOfSight:
            sText = "DONT_NEED_LINE_OF_SIGHT";
      }
      this.api.ui.showTooltip(this.api.lang.getText(sText),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
