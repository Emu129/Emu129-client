// Une catégorie de succès de Dofus Retro (EMU129-62), et la part de ses succès déjà obtenus
class dofus.datacenter.achievements.Category extends dofus.utils.ApiElement
{
   var api;
   var dispatchEvent;
   var _aSubcategoryIDs;
   var _nFinishedCount;
   var _nIconID;
   var _nID;
   var _nParentID;
   var _nTotalCount;
   var _sName;
   // La page d'ensemble est rangée avec les catégories
   static var SYNTHESIS = 1;
   static var ICONS_PATH = "achievements/categories/";
   static var SUBCATEGORY_ICON = -1;
   function Category(nID)
   {
      super();
      mx.events.EventDispatcher.initialize(this);
      var oText = this.api.lang.getAchievementCategory(nID);
      this._nID = nID;
      this._sName = oText.n;
      this._nIconID = oText.i;
      this._nParentID = oText.p;
      this._aSubcategoryIDs = oText.s;
      this.refresh();
   }
   function get ID()
   {
      return this._nID;
   }
   function get name()
   {
      return this._sName;
   }
   function get iconID()
   {
      return this._nIconID;
   }
   function get isSubcategory()
   {
      return this._nParentID != -1;
   }
   function get subcategoryIDs()
   {
      return this._aSubcategoryIDs;
   }
   function get iconFile()
   {
      return dofus.Constants.CLIPS_PATH + ICONS_PATH + (!this.isSubcategory ? this._nIconID : SUBCATEGORY_ICON) + ".swf";
   }
   function get finishedCount()
   {
      return this._nFinishedCount;
   }
   function get totalCount()
   {
      return this._nTotalCount;
   }
   function get percent()
   {
      return getPercent(this._nFinishedCount,this._nTotalCount);
   }
   static function getPercent(nFinished, nTotal)
   {
      return nTotal == 0 ? 0 : Math.floor(100 * nFinished / nTotal);
   }
   function refresh()
   {
      var aIDs = this._aSubcategoryIDs.length == 0 ? [this._nID] : this._aSubcategoryIDs;
      this._nFinishedCount = 0;
      this._nTotalCount = 0;
      var i = 0;
      while(i < aIDs.length)
      {
         var aAchievements = this.api.datacenter.Player.Achievements.getByCategory(aIDs[i],false);
         var j = 0;
         while(j < aAchievements.length)
         {
            this._nTotalCount = this._nTotalCount + 1;
            if(aAchievements[j].isFinished)
            {
               this._nFinishedCount = this._nFinishedCount + 1;
            }
            j = j + 1;
         }
         i = i + 1;
      }
      this.dispatchEvent({type:"completionChanged"});
   }
}
