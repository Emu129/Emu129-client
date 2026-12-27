class dofus.datacenter.Waypoint extends Object
{
   var _bCurrent;
   var _bRespawn;
   var _nCost;
   var _nID;
   var api;
   var fieldToSort;
   function Waypoint(nID, bCurrent, bRespawn, nCost)
   {
      super();
      this.api = _global.API;
      this._nID = nID;
      this._bCurrent = bCurrent;
      this._bRespawn = bRespawn;
      this._nCost = nCost;
      this.fieldToSort = this.areaName + this.subareaName;
   }
   function get id()
   {
      return this._nID;
   }
   function get name()
   {
      return this.api.kernel.MapsServersManager.getMapName(this._nID);
   }
   function get coordinates()
   {
      return this.api.lang.getMapText(this._nID).x + ", " + this.api.lang.getMapText(this._nID).y;
   }
   function get subareaName()
   {
      return this.api.lang.getMapSubAreaName(this.api.lang.getMapText(this._nID).sa);
   }
   function get areaName()
   {
      return this.api.lang.getMapAreaInfos(this.api.lang.getMapText(this._nID).sa).area.n;
   }
   function set isRespawn(bRespawn)
   {
      this._bRespawn = bRespawn;
   }
   function get isRespawn()
   {
      return this._bRespawn;
   }
   function get isCurrent()
   {
      return this._bCurrent;
   }
   function get cost()
   {
      return this._nCost;
   }
}
