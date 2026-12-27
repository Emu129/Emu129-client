// Case à cocher. Selon _bOnlyThem, elle garde seulement les éléments qui ont la propriété, ou les ajoute aux autres.
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterCheck extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _btnCheck;
   var _lblContent;
   var _sText;
   var _sProperty;
   var _bOnlyThem = false;
   var _bDefault = false;
   var _bChecked;
   function FilterCheck()
   {
      super();
   }
   function createChildren()
   {
      if(this._bChecked == undefined)
      {
         this._bChecked = this._bDefault;
      }
      super.createChildren();
   }
   function initData()
   {
      this._lblContent.text = this.api.lang.getText(this._sText);
      this._btnCheck.selected = this._bChecked;
   }
   function addListeners()
   {
      this._btnCheck.addEventListener("click",this);
   }
   function accepts(oEntry)
   {
      var bHasProperty = oEntry[this._sProperty] == true;
      return this._bOnlyThem ? bHasProperty || !this._bChecked : !bHasProperty || this._bChecked;
   }
   function reset()
   {
      this._bChecked = this._bDefault;
      this._btnCheck.selected = this._bChecked;
   }
   function click(oEvent)
   {
      this._bChecked = this._btnCheck.selected;
      this.notifyChange();
   }
}
