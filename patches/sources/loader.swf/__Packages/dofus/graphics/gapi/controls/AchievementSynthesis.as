// Page d'ensemble des succès : la progression totale, puis celle de chaque catégorie (EMU129-62)
class dofus.graphics.gapi.controls.AchievementSynthesis extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _mcBigItem;
   var _mcItems;
   var _mcPlacer;
   var _nContentHeight;
   var api;
   var createEmptyMovieClip;
   var getNextHighestDepth;
   static var CLASS_NAME = "AchievementSynthesis";
   static var COLUMNS = 2;
   static var ITEM_WIDTH = 175;
   static var ITEM_HEIGHT = 53.5;
   static var MARGIN_X = 10;
   static var MARGIN_Y = 7;
   function AchievementSynthesis()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function get contentHeight()
   {
      return this._nContentHeight;
   }
   function show(eaCategories)
   {
      if(this._mcItems == undefined)
      {
         this._mcItems = this.createEmptyMovieClip("_mcItems",this.getNextHighestDepth());
         this._mcItems._x = this._mcPlacer._x;
         this._mcItems._y = this._mcPlacer._y;
      }
      var nFinished = 0;
      var nTotal = 0;
      var nItem = 0;
      var i = 0;
      while(i < eaCategories.length)
      {
         var oCategory = eaCategories[i];
         if(!oCategory.isSubcategory && oCategory.ID != dofus.datacenter.achievements.Category.SYNTHESIS)
         {
            var mcItem = this._mcItems["_mcItem" + nItem];
            if(mcItem == undefined)
            {
               mcItem = this._mcItems.attachMovie("AchievementSynthesisItem","_mcItem" + nItem,nItem,{_x:nItem % COLUMNS * (ITEM_WIDTH + MARGIN_X),_y:Math.floor(nItem / COLUMNS) * (ITEM_HEIGHT + MARGIN_Y)});
            }
            mcItem.show(oCategory.ID,oCategory.name,oCategory.percent);
            nFinished += oCategory.finishedCount;
            nTotal += oCategory.totalCount;
            nItem = nItem + 1;
         }
         i = i + 1;
      }
      this._nContentHeight = this._mcPlacer._y + Math.ceil(nItem / COLUMNS) * (ITEM_HEIGHT + MARGIN_Y) - MARGIN_Y;
      this._mcBigItem.show(dofus.datacenter.achievements.Category.SYNTHESIS,this.api.lang.getText("PROGRESS"),dofus.datacenter.achievements.Category.getPercent(nFinished,nTotal));
   }
}
