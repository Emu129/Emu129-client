// Étiquette d'une recherche ciblée (monstres d'un groupe, d'un territoire, qui laissent un objet…), qu'on peut fermer
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterTag extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _btnClose;
   var _lblText;
   var _sLabel;
   var _sProperty;
   var _oAccepted;
   var _aValues;
   function FilterTag()
   {
      super();
   }
   function createChildren()
   {
      this._oAccepted = {};
      var i = 0;
      while(i < this._aValues.length)
      {
         this._oAccepted[this._aValues[i]] = true;
         i = i + 1;
      }
      super.createChildren();
   }
   function initData()
   {
      this._lblText.text = this._sLabel;
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
   }
   function accepts(oEntry)
   {
      var oValue = oEntry[this._sProperty];
      if(!(oValue instanceof Array))
      {
         return this._oAccepted[oValue] == true;
      }
      var i = 0;
      while(i < oValue.length)
      {
         if(this._oAccepted[oValue[i]])
         {
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   function click(oEvent)
   {
      this._mcFilterList.removeTag();
      this._mcFilterList.onFilterChanged(this);
   }
}
