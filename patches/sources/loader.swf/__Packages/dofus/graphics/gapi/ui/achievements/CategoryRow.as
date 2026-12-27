// Ligne d'une catégorie de succès (EMU129-62) ; une sous-catégorie est décalée sous la sienne
class dofus.graphics.gapi.ui.achievements.CategoryRow extends ank.gapi.core.UIBasicComponent
{
   var _lblName;
   var _lblProgression;
   var _ldrIcon;
   var _mcList;
   var _nIconX;
   var _nNameWidth;
   var _nNameX;
   static var SUBCATEGORY_SHIFT = 16;
   function CategoryRow()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function init()
   {
      super.init(false);
   }
   function setValue(bUsed, sSuggested, oCategory)
   {
      if(!bUsed)
      {
         if(this._lblName.text != undefined)
         {
            this._lblName.text = "";
            this._lblProgression.text = "";
            this._ldrIcon.contentPath = "";
         }
         return undefined;
      }
      if(this._nIconX == undefined)
      {
         this._nIconX = this._ldrIcon._x;
         this._nNameX = this._lblName._x;
         this._nNameWidth = this._lblName.width;
      }
      var nShift = !oCategory.isSubcategory ? 0 : SUBCATEGORY_SHIFT;
      this._ldrIcon._x = this._nIconX + nShift;
      this._lblName._x = this._nNameX + nShift;
      this._lblName.width = this._nNameWidth - nShift;
      this._lblName.text = oCategory.name + this.getExpandMark(oCategory);
      this._lblProgression.text = oCategory.ID != dofus.datacenter.achievements.Category.SYNTHESIS ? oCategory.percent + "%" : "";
      this._ldrIcon.contentPath = oCategory.iconFile;
   }
   function getExpandMark(oCategory)
   {
      if(oCategory.subcategoryIDs.length == 0)
      {
         return "";
      }
      return !oCategory.isExpanded ? " (+)" : " (-)";
   }
}
