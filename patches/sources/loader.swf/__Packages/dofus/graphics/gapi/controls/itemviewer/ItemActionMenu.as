// Menu d'un objet, comme dans Dofus Retro : bouton d'action de sa fiche, ou clic droit sur l'objet (EMU129-132).
class dofus.graphics.gapi.controls.itemviewer.ItemActionMenu
{
   // oViewer : fiche (ItemViewer) de la fenêtre où est l'objet. Elle dit ce que la fenêtre permet et le lui transmet.
   // Sans elle, il reste ce qui ne dépend pas de la fenêtre.
   static function show(oApi, oItem, oViewer)
   {
      var oMenu = oApi.ui.createPopupMenu();
      oMenu.addStaticItem(oItem.name);
      if(oViewer.useButton && oItem.canUse)
      {
         oMenu.addItem(oApi.lang.getText("CLICK_TO_USE"),oViewer,oViewer.dispatchEvent,[{type:"useItem",item:oItem}]);
         if(oItem.Quantity > 1)
         {
            oMenu.addItem(oApi.lang.getText("CLICK_TO_BATCH_USE"),oViewer,oViewer.dispatchEvent,[{type:"batchUseItem",item:oItem}]);
         }
      }
      if(oItem.canBeFavorite && oApi.datacenter.Player.Inventory.findFirstItem("ID",oItem.ID).item.unicID == oItem.unicID)
      {
         oMenu.addItem(oApi.lang.getText(!oItem.isLock ? "FAV_ITEM" : "UNFAV_ITEM"),oApi.network.Items,oApi.network.Items.setFavorite,[oItem.ID,!oItem.isLock],oApi.datacenter.Exchange == undefined);
      }
      oMenu.addItem(oApi.lang.getText("CLICK_TO_INSERT"),oApi.kernel.GameManager,oApi.kernel.GameManager.insertItemInChat,[oItem]);
      if(oViewer.targetButton && oItem.canTarget)
      {
         oMenu.addItem(oApi.lang.getText("CLICK_TO_TARGET"),oViewer,oViewer.dispatchEvent,[{type:"targetItem",item:oItem}]);
      }
      oMenu.addItem(oApi.lang.getText("ASSOCIATE_RECEIPTS"),dofus.graphics.gapi.controls.itemviewer.ItemActionMenu,dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.showRecipes,[oApi,oItem]);
      var nItemID = oItem.unicID;
      if(dofus.graphics.gapi.controls.encyclopedia.ItemsTab.getKindOfItem(nItemID) != undefined)
      {
         oMenu.addItem(oApi.lang.getText("VIEW_IN_ENCYCLOPEDIA"),dofus.graphics.gapi.ui.Encyclopedia,dofus.graphics.gapi.ui.Encyclopedia.openForItem,[nItemID]);
      }
      if(dofus.utils.BestiaryData.getOwners(nItemID).length > 0)
      {
         oMenu.addItem(oApi.lang.getText("DISPLAY_MONSTERS_WHO_DROP_ITEM"),dofus.graphics.gapi.ui.Encyclopedia,dofus.graphics.gapi.ui.Encyclopedia.openForDrop,[nItemID]);
      }
      // Un objet qui n'est à personne (ingrédient d'une recette, pièce d'une panoplie) porte le numéro 0
      if(oViewer.destroyButton && (oItem.canDestroy && oItem.ID != 0))
      {
         oMenu.addItem(oApi.lang.getText("CLICK_TO_DESTROY"),oViewer,oViewer.dispatchEvent,[{type:"destroyItem",item:oItem}],!oItem.isLock);
      }
      oMenu.show(_root._xmouse,_root._ymouse);
   }
   static function showRecipes(oApi, oItem)
   {
      oApi.ui.loadUIComponent("ItemUtility","ItemUtility",{item:oItem},{bAlwaysOnTop:true});
   }
}
