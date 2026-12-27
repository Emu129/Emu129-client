class dofus.datacenter.PrismPoint extends Object
{
   var _atkNear;
   var _nCost;
   var _nMapId;
   var api;
   var fieldToSort;
   function PrismPoint(map, cost, attackNear)
   {
      super();
      this.api = _global.API;
      this._nMapId = map;
      this._nCost = cost;
      this._atkNear = attackNear;
      this.fieldToSort = this.areaName + this.name;
   }
   function get cost()
   {
      return this._nCost;
   }
   function get mapID()
   {
      return this._nMapId;
   }
   function get attackNear()
   {
      return this._atkNear;
   }
   function get coordinates()
   {
      return this.x + ", " + this.y;
   }
   function get x()
   {
      return this.api.lang.getMapText(this._nMapId).x;
   }
   function get y()
   {
      return this.api.lang.getMapText(this._nMapId).y;
   }
   function get name()
   {
      return this.api.lang.getMapSubAreaName(this.api.lang.getMapText(this._nMapId).sa);
   }
   function get areaName()
   {
      return this.api.lang.getMapAreaInfos(this.api.lang.getMapText(this._nMapId).sa).area.n;
   }
}
