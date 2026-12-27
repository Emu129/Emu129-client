// Case d'un butin de l'encyclopédie (EMU129-147) : le cadre dit s'il est rare, le fond si l'on peut l'obtenir
class dofus.graphics.gapi.controls.encyclopedia.LootFrame
{
   static var RARE_BORDER = {ra:0,rb:220,ga:0,gb:220,ba:0,bb:220,aa:100,ab:255};
   static var VERY_RARE_BORDER = {ra:0,rb:255,ga:0,gb:210,ba:0,bb:0,aa:100,ab:255};
   static var COMMON_BORDER = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0,aa:0,ab:0};
   static var QUEST_BACKGROUND = {ra:50,rb:0,ga:100,gb:0,ba:50,bb:0,aa:100,ab:0};
   static var OUT_OF_REACH_BACKGROUND = {ra:100,rb:0,ga:50,gb:0,ba:50,bb:0,aa:100,ab:0};
   static var NORMAL_BACKGROUND = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0,aa:100,ab:0};
   static function decorate(ctrLoot)
   {
      var oDrop = ctrLoot.contentData;
      var oBorder = COMMON_BORDER;
      if(oDrop.isVeryRare)
      {
         oBorder = VERY_RARE_BORDER;
      }
      else if(oDrop.isRare)
      {
         oBorder = RARE_BORDER;
      }
      var oBackground = NORMAL_BACKGROUND;
      if(oDrop.isOutOfReach)
      {
         oBackground = OUT_OF_REACH_BACKGROUND;
      }
      else if(oDrop.isQuest)
      {
         oBackground = QUEST_BACKGROUND;
      }
      new Color(ctrLoot._mcBorder).setTransform(oBorder);
      new Color(ctrLoot._mcBg).setTransform(oBackground);
      ctrLoot.cornerIcon = oDrop.isQuest && !oDrop.isOutOfReach ? "QuestBook" : "";
   }
   static function click(oApi, oDrop)
   {
      if(oDrop == undefined)
      {
         return undefined;
      }
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         oApi.kernel.GameManager.insertItemInChat(oDrop);
      }
      else
      {
         dofus.graphics.gapi.ui.EncyclopediaDetailsWindow.openForItem(new dofus.datacenter.Item(0,oDrop.unicID,1));
      }
   }
}
