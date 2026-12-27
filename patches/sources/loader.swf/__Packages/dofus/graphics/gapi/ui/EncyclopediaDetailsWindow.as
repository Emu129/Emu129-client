// Fiche d'un objet ou d'un monstre dans sa propre fenêtre (EMU129-147) : liens du chat, butins, ingrédients
class dofus.graphics.gapi.ui.EncyclopediaDetailsWindow extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var addToQueue;
   var _btnClose;
   var _mcPlacer;
   var _mcSheet;
   var _oContent;
   static var CLASS_NAME = "EncyclopediaDetailsWindow";
   static var SHEET_DEPTH = 1000;
   function EncyclopediaDetailsWindow()
   {
      super();
   }
   // {item} ou {monsterID}
   function set content(oContent)
   {
      this._oContent = oContent;
      if(this.initialized)
      {
         this.showSheet();
      }
   }
   static function openForItem(oItem)
   {
      openWindow({item:oItem});
   }
   static function openForMonster(nMonsterID)
   {
      openWindow({monsterID:nMonsterID});
   }
   static function openWindow(oContent)
   {
      _global.API.ui.loadUIComponent("EncyclopediaDetailsWindow","EncyclopediaDetailsWindow",{content:oContent},{bStayIfPresent:true,bAlwaysOnTop:true});
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.gapi.hideTooltip();
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.showSheet});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
   }
   function showSheet()
   {
      this._mcSheet.removeMovieClip();
      var oParams = {_x:this._mcPlacer._x,_y:this._mcPlacer._y};
      var sSymbol = "EncyclopediaMonsterSheet";
      if(this._oContent.item != undefined)
      {
         oParams._oItem = this._oContent.item;
         sSymbol = dofus.graphics.gapi.controls.encyclopedia.ItemsTab.getSheetOfItem(this._oContent.item.unicID);
      }
      else
      {
         oParams._nMonsterID = this._oContent.monsterID;
      }
      this.attachMovie(sSymbol,"_mcSheet",SHEET_DEPTH,oParams);
      // La croix reste au-dessus de la fiche
      this._btnClose.swapDepths(SHEET_DEPTH + 1);
   }
   function click(oEvent)
   {
      this.callClose();
   }
}
