// Ligne d'un objet dans l'encyclopédie (EMU129-147)
class dofus.graphics.gapi.controls.encyclopedia.ItemRow extends ank.gapi.core.UIBasicComponent
{
   var addToQueue;
   var _btnViewCraft;
   var _btnViewMonsters;
   var _ctrIcon;
   var _lblCategory;
   var _lblLevel;
   var _lblName;
   var _ldrType;
   var _mcIconBackground;
   var _mcList;
   var _oEntry;
   var _nNameY;
   var _nCategoryY;
   static var ONE_LINE_HEIGHT = 20;
   static var TWO_LINES_OFFSET = 6;
   function ItemRow()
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
   function get tab()
   {
      return this._mcList._parent._parent;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this._nNameY = this._lblName._y;
      this._nCategoryY = this._lblCategory._y;
      this.showControls(false);
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      var aControls = [this._ctrIcon,this._ldrType,this._btnViewCraft,this._btnViewMonsters];
      var i = 0;
      while(i < aControls.length)
      {
         aControls[i].addEventListener("click",this);
         aControls[i].addEventListener("over",this);
         aControls[i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function showControls(bShow)
   {
      this._mcIconBackground._visible = bShow;
      this._ctrIcon._visible = bShow;
      this._ldrType._visible = bShow;
      this._btnViewCraft._visible = bShow && this._oEntry.craftable;
      this._btnViewMonsters._visible = bShow && this._oEntry.droppable;
   }
   function setValue(bUsed, sSuggested, oEntry)
   {
      this._oEntry = bUsed ? oEntry : undefined;
      this.showControls(bUsed);
      if(!bUsed)
      {
         if(this._lblName.text != undefined)
         {
            this._lblName.text = "";
            this._lblCategory.text = "";
            this._lblLevel.text = "";
         }
         return undefined;
      }
      this._lblName.styleName = this.getStyleName() + "LeftSmallBoldLabel";
      this._lblName.text = oEntry.name;
      this._lblCategory.text = oEntry.categoryName;
      this._lblLevel.text = String(oEntry.level);
      this._ctrIcon.contentPath = dofus.Constants.ITEMS_PATH + oEntry.category + "/" + oEntry.gfxID + ".swf";
      this._ctrIcon.cornerIcon = this.getCornerIcon();
      this._ldrType.contentPath = this.getStyleName();
      // Un texte sur deux lignes remonte pour rester au milieu de la ligne
      this._lblName._y = this._nNameY - (this._lblName.textHeight <= ONE_LINE_HEIGHT ? 0 : TWO_LINES_OFFSET);
      this._lblCategory._y = this._nCategoryY - (this._lblCategory.textHeight <= ONE_LINE_HEIGHT ? 0 : TWO_LINES_OFFSET);
   }
   function getStyleName()
   {
      if(this._oEntry.ethereal)
      {
         return "Ethereal";
      }
      return this._oEntry.setID == undefined ? "Brown" : "ItemSet";
   }
   function getCornerIcon()
   {
      if(this._oEntry.twoHanded)
      {
         return "ItemViewerTwoHand";
      }
      return this._oEntry.targetable ? "ItemViewerTarget" : "";
   }
   function click(oEvent)
   {
      var oItem = new dofus.datacenter.Item(0,this._oEntry.id,1);
      switch(oEvent.target)
      {
         case this._ctrIcon:
            if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
            {
               this.api.kernel.GameManager.insertItemInChat(oItem);
            }
            else
            {
               this.tab.showSheet(this._oEntry);
            }
            break;
         case this._btnViewCraft:
            dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.showRecipes(this.api,oItem);
            break;
         case this._btnViewMonsters:
            dofus.graphics.gapi.ui.Encyclopedia.openForDrop(this._oEntry.id);
         default:
            return;
      }
   }
   function over(oEvent)
   {
      switch(oEvent.target)
      {
         case this._ctrIcon:
            var sBottom = undefined;
            if(this._oEntry.twoHanded)
            {
               sBottom = this.api.lang.getText("TWO_HANDS_WEAPON");
            }
            else if(this._oEntry.targetable)
            {
               sBottom = this.api.lang.getText("ITEM_TARGETABLE");
            }
            new dofus.datacenter.Item(0,this._oEntry.id,1).showDetailedTooltip(this._ctrIcon,sBottom);
            break;
         case this._ldrType:
            if(this._oEntry.ethereal)
            {
               this.api.ui.showTooltip(this.api.lang.getText("TEXT_ETHEREAL_WEAPON"),this._ldrType,-20);
            }
            else if(this._oEntry.setID != undefined)
            {
               this.api.ui.showTooltip(this.api.lang.getItemSetText(this._oEntry.setID).n,this._ldrType,-20);
            }
            break;
         case this._btnViewCraft:
            this.api.ui.showTooltip(this.api.lang.getText("ASSOCIATE_RECEIPTS"),this._btnViewCraft,-20);
            break;
         case this._btnViewMonsters:
            this.api.ui.showTooltip(this.api.lang.getText("DISPLAY_MONSTERS_WHO_DROP_ITEM"),this._btnViewMonsters,-20);
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
