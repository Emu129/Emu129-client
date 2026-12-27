// Choix d'une catégorie dans une liste. L'élément en porte une seule, ou plusieurs dans un tableau.
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterCategory extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _cbList;
   var _aChoices;
   var _sProperty;
   var _nSelected;
   static var NO_CHOICE = -1;
   static var ROW_COUNT = 8;
   function FilterCategory()
   {
      super();
   }
   function createChildren()
   {
      this._nSelected = NO_CHOICE;
      super.createChildren();
   }
   function initData()
   {
      var eaChoices = new ank.utils.ExtendedArray();
      eaChoices.push({label:this.api.lang.getText("WITHOUT_TYPE_FILTER"),id:NO_CHOICE});
      var i = 0;
      while(i < this._aChoices.length)
      {
         this._aChoices[i].sortName = dofus.utils.TextSearch.normalize(this._aChoices[i].label);
         i = i + 1;
      }
      this._aChoices.sortOn("sortName");
      i = 0;
      while(i < this._aChoices.length)
      {
         eaChoices.push(this._aChoices[i]);
         i = i + 1;
      }
      this._cbList.mcListParent = "_root";
      this._cbList.rowCount = ROW_COUNT;
      this._cbList.dataProvider = eaChoices;
      this._cbList.selectedIndex = 0;
   }
   function addListeners()
   {
      this._cbList.addEventListener("itemSelected",this);
   }
   function accepts(oEntry)
   {
      if(this._nSelected == NO_CHOICE)
      {
         return true;
      }
      var oValue = oEntry[this._sProperty];
      if(!(oValue instanceof Array))
      {
         return Number(oValue) == this._nSelected;
      }
      var i = 0;
      while(i < oValue.length)
      {
         if(Number(oValue[i]) == this._nSelected)
         {
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   function reset()
   {
      this._cbList.selectedIndex = 0;
      this._nSelected = NO_CHOICE;
   }
   function close()
   {
      this._cbList.removeList();
   }
   function itemSelected(oEvent)
   {
      this._nSelected = this._cbList.selectedItem.id;
      this.notifyChange();
   }
}
