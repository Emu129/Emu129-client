class dofus.datacenter.Hint extends Object
{
   var _oData;
   var api;
   function Hint(data)
   {
      super();
      this.api = _global.API;
      this._oData = data;
   }
   function get mapID()
   {
      return this._oData.m;
   }
   function get name()
   {
      return this._oData.n;
   }
   function get category()
   {
      return this.api.lang.getHintsCategory(this.categoryID).n;
   }
   function get categoryID()
   {
      return this._oData.c;
   }
   function get coordinates()
   {
      return "[" + this.x + ", " + this.y + "]";
   }
   function get x()
   {
      if(this._oData.m == undefined)
      {
         return this._oData.x;
      }
      return this.api.lang.getMapText(this._oData.m).x;
   }
   function get y()
   {
      if(this._oData.m == undefined)
      {
         return this._oData.y;
      }
      return this.api.lang.getMapText(this._oData.m).y;
   }
   function get superAreaID()
   {
      var _loc2_ = this.api.lang.getMapText(this._oData.m).sa;
      var _loc3_ = this.api.lang.getMapSubAreaText(_loc2_).a;
      var _loc4_ = this.api.lang.getMapAreaText(_loc3_).sua;
      return _loc4_;
   }
   function get gfx()
   {
      return this._oData.g;
   }
   // Les prismes des régions conquises, sous la forme des repères de la lang
   static function getPrismHints()
   {
      var api = _global.API;
      var aAreas = api.datacenter.Conquest.worldDatas.areas;
      var aHints = [];
      var i = 0;
      while(i < aAreas.length)
      {
         var bBontarian = aAreas[i].alignment == 1;
         if(bBontarian || aAreas[i].alignment == 2)
         {
            aHints.push({g:(!bBontarian ? 421 : 420),m:aAreas[i].prism,n:api.lang.getText(!bBontarian ? "BRAKMARIAN_PRISM" : "BONTARIAN_PRISM"),superAreaID:api.lang.getMapAreaText(aAreas[i].id).a});
         }
         i = i + 1;
      }
      return aHints;
   }
}
