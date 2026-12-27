class dofus.graphics.gapi.ui.bigstore.BigStoreSellFilter implements dofus.graphics.gapi.controls.inventoryviewer.IInventoryFilter
{
   var _nMaximalLevel = null;
   var _aAllowedTypes = null;
   function BigStoreSellFilter(maximalLevel, allowedTypes)
   {
      this._nMaximalLevel = maximalLevel;
      this._aAllowedTypes = allowedTypes;
   }
   function isItemListed(item)
   {
      if(!item.canBeExchange || item.isAssociate)
      {
         return false;
      }
      if(this._nMaximalLevel != null && item.level > this._nMaximalLevel)
      {
         return false;
      }
      for(var i in this._aAllowedTypes)
      {
         if(item.realType == Number(this._aAllowedTypes[i]))
         {
            return true;
         }
      }
      return false;
   }
}
