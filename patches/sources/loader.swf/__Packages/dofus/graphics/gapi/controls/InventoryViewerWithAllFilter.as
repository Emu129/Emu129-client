class dofus.graphics.gapi.controls.InventoryViewerWithAllFilter extends dofus.graphics.gapi.controls.InventoryViewer
{
   var _aSelectedSuperTypes;
   var _btnFilterAll;
   var _btnSelectedFilterButton;
   var _lblFilter;
   var _nCurrentFilterID;
   var api;
   static var DEFAULT_FILTER = 3;
   static var FILTER_ID_ALL = 3;
   static var FILTER_ALL = [true,true,true,true,true,true,true,true,true,true,true,true,true,true,false];
   function InventoryViewerWithAllFilter()
   {
      super();
   }
   function setFilter(nFilter)
   {
      if(nFilter == this._nCurrentFilterID)
      {
         return undefined;
      }
      if(nFilter == FILTER_ID_ALL)
      {
         this.click({target:this._btnFilterAll});
         this._btnFilterAll.selected = true;
      }
      else
      {
         super.setFilter(nFilter);
      }
   }
   function createChildren()
   {
      super.createChildren();
   }
   function addListeners()
   {
      super.addListeners();
      this._btnFilterAll.addEventListener("click",this);
      this._btnFilterAll.addEventListener("over",this);
      this._btnFilterAll.addEventListener("out",this);
   }
   function getDefaultFilter()
   {
      return FILTER_ID_ALL;
   }
   function setPreferedFilter()
   {
      this.setFilter(this.getDefaultFilter());
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnFilterAll)
      {
         if(oEvent.target != this._btnSelectedFilterButton)
         {
            this._btnSelectedFilterButton.selected = false;
            this._btnSelectedFilterButton = oEvent.target;
            this._aSelectedSuperTypes = FILTER_ALL;
            this._lblFilter.text = this.api.lang.getText("ALL");
            this._nCurrentFilterID = FILTER_ID_ALL;
            this.updateData();
         }
         else
         {
            oEvent.target.selected = true;
         }
      }
      else
      {
         super.click(oEvent);
      }
   }
   function over(oEvent)
   {
      if(oEvent.target == this._btnFilterAll)
      {
         this.api.ui.showTooltip(this.api.lang.getText("ALL"),oEvent.target,-20);
      }
      else
      {
         super.over(oEvent);
      }
   }
}
