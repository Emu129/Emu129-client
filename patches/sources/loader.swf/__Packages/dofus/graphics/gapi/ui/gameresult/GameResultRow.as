class dofus.graphics.gapi.ui.gameresult.GameResultRow
{
   // Ce que partagent les lignes des fenêtres de fin de combat, complètes et compactes (EMU129-138)
   static var MAX_LEVEL = 200;
   function GameResultRow()
   {
   }
   // Un nombre avec ses séparateurs de milliers, sDefault s'il manque
   static function formatNumber(nValue, sDefault)
   {
      if(nValue == undefined || (String(nValue) == "" || _global.isNaN(Number(nValue))))
      {
         return sDefault;
      }
      return String(new ank.utils.ExtendedString(nValue).addMiddleChar(_global.API.lang.getConfigText("THOUSAND_SEPARATOR"),3));
   }
   static function getExperienceMaximum(oItem)
   {
      return oItem.level != MAX_LEVEL ? oItem.maxxp : oItem.xp;
   }
   // Barre double : la valeur d'avant le combat par-dessus la valeur d'après
   static function showGain(pbBar, nMinimum, nMaximum, nValue, nGain)
   {
      var _loc7_ = _global.isNaN(nGain) ? 0 : nGain;
      pbBar.minimum = nMinimum;
      pbBar.maximum = nMaximum;
      pbBar.styleName = _loc7_ >= 0 ? "BrownProgressBarGain" : "BrownProgressBarLoss";
      pbBar.value = Math.max(nValue,nValue - _loc7_);
      pbBar.uberValue = Math.min(nValue,nValue - _loc7_);
   }
   static function showExperience(pbBar, oItem)
   {
      showGain(pbBar,oItem.minxp,getExperienceMaximum(oItem),oItem.xp,oItem.winxp);
   }
   // Les nMaximum premiers objets dans les cases _ctr0, _ctr1… de la ligne ; la bulle annonce les autres
   static function showItems(mcRow, aItems, nMaximum)
   {
      aItems.sortOn(["_itemLevel","_itemName"],Array.DESCENDING | Array.NUMERIC);
      var _loc5_ = 0;
      var _loc6_;
      while(_loc5_ < nMaximum)
      {
         _loc6_ = mcRow["_ctr" + _loc5_];
         _loc6_.contentData = aItems[_loc5_];
         _loc6_._visible = aItems[_loc5_] != undefined;
         _loc5_ = _loc5_ + 1;
      }
      mcRow._ldrAllDrop._visible = aItems.length > nMaximum;
   }
   static function listenItems(mcRow, nMaximum)
   {
      var _loc4_ = 0;
      while(_loc4_ < nMaximum)
      {
         listen(mcRow,mcRow["_ctr" + _loc4_]);
         mcRow["_ctr" + _loc4_].addEventListener("click",mcRow);
         _loc4_ = _loc4_ + 1;
      }
      listen(mcRow,mcRow._ldrAllDrop);
   }
   static function listen(mcRow, mcControl)
   {
      mcControl.addEventListener("over",mcRow);
      mcControl.addEventListener("out",mcRow);
   }
   static function showItemTooltip(mcList, mcControl)
   {
      var _loc4_ = mcControl.contentData;
      if(_loc4_ != undefined)
      {
         mcList.gapi.showTooltip(_loc4_.Quantity + " x " + _loc4_.name,mcControl,-20,undefined,_loc4_.style + "ToolTip");
      }
   }
   static function getItemsText(aItems)
   {
      var _loc3_ = new Array();
      var _loc4_ = 0;
      while(_loc4_ < aItems.length)
      {
         _loc3_.push(aItems[_loc4_].Quantity + " x " + aItems[_loc4_].name);
         _loc4_ = _loc4_ + 1;
      }
      return _loc3_.join("\n");
   }
   static function insertItemInChat(oItem)
   {
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY) && oItem != undefined)
      {
         _global.API.kernel.GameManager.insertItemInChat(oItem);
      }
   }
   // « xp / maximum », et ce qui manque au personnage du joueur pour son prochain niveau
   static function getExperienceText(oItem)
   {
      var _loc3_ = _global.API;
      var _loc4_ = formatNumber(oItem.xp,"0") + " / " + formatNumber(getExperienceMaximum(oItem),"0") + " <b>" + _loc3_.lang.getText("WORD_XP") + "</b>";
      var _loc5_ = _loc3_.datacenter.Player;
      if(oItem.id == _loc5_.ID && _loc5_.Level < MAX_LEVEL)
      {
         _loc4_ += "\n\n" + _loc3_.lang.getText("NEXT_LEVEL") + " " + Math.floor((_loc5_.XP - _loc5_.XPlow) / (_loc5_.XPhigh - _loc5_.XPlow) * 100) + "%";
         _loc4_ += "\n" + _loc3_.lang.getText("REQUIRED") + " " + formatNumber(_loc5_.XPhigh - _loc5_.XP,"0");
      }
      return _loc4_;
   }
}
