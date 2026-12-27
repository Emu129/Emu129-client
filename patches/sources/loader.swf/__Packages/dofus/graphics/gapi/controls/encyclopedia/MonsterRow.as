// Ligne d'un monstre dans l'encyclopédie (EMU129-147), avec ses quatre butins les plus fréquents
class dofus.graphics.gapi.controls.encyclopedia.MonsterRow extends ank.gapi.core.UIBasicComponent
{
   var addToQueue;
   var _lblCategory;
   var _lblLevel;
   var _lblName;
   var _ldrIcon;
   var _mcList;
   var _oEntry;
   var _nLevelY;
   static var LOOT_COUNT = 4;
   static var ONE_LINE_HEIGHT = 20;
   static var TWO_LINES_OFFSET = 6;
   function MonsterRow()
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
      this._nLevelY = this._lblLevel._y;
      this.showLoots([]);
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._ldrIcon.addEventListener("initialization",this);
      var i = 0;
      while(i < LOOT_COUNT)
      {
         this["_ctr" + i].addEventListener("click",this);
         this["_ctr" + i].addEventListener("over",this);
         this["_ctr" + i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function setValue(bUsed, sSuggested, oEntry)
   {
      this._oEntry = bUsed ? oEntry : undefined;
      if(!bUsed)
      {
         this.showLoots([]);
         this._ldrIcon.contentPath = "";
         if(this._lblName.text != undefined)
         {
            this._lblName.text = "";
            this._lblCategory.text = "";
            this._lblLevel.text = "";
         }
         return undefined;
      }
      this._ldrIcon.contentPath = dofus.Constants.ARTWORKS_BIG_PATH + oEntry.gfxID + ".swf";
      this._lblName.text = oEntry.name;
      this._lblCategory.text = oEntry.categoryName;
      this._lblLevel.text = oEntry.levelText;
      this._lblLevel._y = this._nLevelY - (this._lblLevel.textHeight <= ONE_LINE_HEIGHT ? 0 : TWO_LINES_OFFSET);
      this.showLoots(dofus.utils.BestiaryData.getDrops(oEntry.id));
   }
   function showLoots(aDrops)
   {
      var i = 0;
      while(i < LOOT_COUNT)
      {
         var ctrLoot = this["_ctr" + i];
         ctrLoot._visible = i < aDrops.length;
         if(ctrLoot._visible)
         {
            ctrLoot.contentData = aDrops[i];
            dofus.graphics.gapi.controls.encyclopedia.LootFrame.decorate(ctrLoot);
         }
         i = i + 1;
      }
   }
   // Le portrait porte un cadre : on le remet à l'origine et à sa taille
   function initialization(oEvent)
   {
      var mcContent = this._ldrIcon.content;
      var mcFrame = mcContent._mcMask;
      mcContent._x = - mcFrame._x;
      mcContent._y = - mcFrame._y;
      this._ldrIcon._xscale = 10000 / mcFrame._xscale;
      this._ldrIcon._yscale = 10000 / mcFrame._yscale;
   }
   function click(oEvent)
   {
      dofus.graphics.gapi.controls.encyclopedia.LootFrame.click(this.api,oEvent.target.contentData);
   }
   function over(oEvent)
   {
      var oDrop = oEvent.target.contentData;
      oDrop.showDetailedTooltip(oEvent.target,oDrop.getInfosText());
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
