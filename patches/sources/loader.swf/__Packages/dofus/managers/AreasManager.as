class dofus.managers.AreasManager extends dofus.utils.ApiElement
{
   var _oAreasCoords;
   var _oCityMaps;
   var _oSubAreaMaps;
   var _oSubAreasCoords;
   var api;
   static var _sSelf = null;
   // Bonta et Brâkmar
   static var CITY_AREA_IDS = [7,11];
   function AreasManager()
   {
      super();
      _sSelf = this;
   }
   static function getInstance()
   {
      return _sSelf;
   }
   function initialize(oAPI)
   {
      super.initialize(oAPI);
      this._oAreasCoords = new Object();
      this._oSubAreasCoords = new Object();
      this._oSubAreaMaps = {};
      this._oCityMaps = {};
      var i = 0;
      while(i < CITY_AREA_IDS.length)
      {
         this._oCityMaps[CITY_AREA_IDS[i]] = [];
         i = i + 1;
      }
      var _loc4_ = this.api.lang.getAllMapsInfos();
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      for(var k in _loc4_)
      {
         _loc5_ = _loc4_[k];
         _loc6_ = this.api.lang.getMapSubAreaText(_loc5_.sa).a;
         _loc7_ = this.api.lang.getMapAreaText(_loc6_).sua;
         _loc8_ = _loc7_ + "_" + _loc5_.x + "_" + _loc5_.y;
         if(this._oAreasCoords[_loc8_] == undefined)
         {
            this._oAreasCoords[_loc8_] = _loc6_;
            this._oSubAreasCoords[_loc8_] = _loc5_.sa;
            if(this._oSubAreaMaps[_loc5_.sa] == undefined)
            {
               this._oSubAreaMaps[_loc5_.sa] = [];
            }
            this._oSubAreaMaps[_loc5_.sa].push({x:_loc5_.x,y:_loc5_.y});
            this._oCityMaps[_loc6_].push({x:_loc5_.x,y:_loc5_.y});
         }
      }
   }
   // Les cases que ce territoire occupe sur la carte du monde
   function getMapsOfSubArea(nSubAreaID)
   {
      return this._oSubAreaMaps[nSubAreaID];
   }
   // Les cases à colorier au survol de ce territoire : toute la cité pour un de ses quartiers, dont les cases se mêlent
   // à celles des égouts (EMU129-254)
   function getMapsAround(nSubAreaID)
   {
      var aCity = this._oCityMaps[this.api.lang.getMapSubAreaText(nSubAreaID).a];
      return aCity == undefined ? this.getMapsOfSubArea(nSubAreaID) : aCity;
   }
   function getAreaIDFromCoordinates(nX, nY, nSuperAreaID)
   {
      if(nSuperAreaID == undefined)
      {
         nSuperAreaID = 0;
      }
      return this._oAreasCoords[nSuperAreaID + "_" + nX + "_" + nY];
   }
   function getSubAreaIDFromCoordinates(nX, nY, nSuperAreaID)
   {
      if(nSuperAreaID == undefined)
      {
         nSuperAreaID = 0;
      }
      return this._oSubAreasCoords[nSuperAreaID + "_" + nX + "_" + nY];
   }
}
