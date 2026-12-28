// Touches tenues sur la carte, comme dans Dofus Retro (EMU129-150) : sans personnages, noms des monstres, sorties
class emu129.battlefield.MapPreview
{
   // Objets de carte qui marquent une sortie
   static var TRIGGER_OBJECTS = [1029,1030,4088];
   var _mcBattlefield;
   var _bSpritesHidden = false;
   var _bMonsterTooltips = false;
   var _nLastTriggersTime = 0;
   function MapPreview(mcBattlefield)
   {
      this._mcBattlefield = mcBattlefield;
   }
   function get api()
   {
      return this._mcBattlefield.api;
   }
   function get areSpritesHidden()
   {
      return this._bSpritesHidden;
   }
   function isAvailable()
   {
      return !(this.api.datacenter.Game.isFight || this.api.kernel.TutorialManager.isTutorialMode);
   }
   // La carte sans personnages, marchands, groupes de monstres ni prismes
   function hideSprites(bHide)
   {
      if(this._bSpritesHidden == bHide || bHide && !this.isAvailable())
      {
         return undefined;
      }
      this._bSpritesHidden = bHide;
      this._mcBattlefield.spritesVisibility.refreshSprites();
   }
   // Le nom et les niveaux de tous les groupes de monstres de la carte
   function showMonsterTooltips(bShow)
   {
      if(this._bMonsterTooltips == bShow || bShow && !this.isAvailable())
      {
         return undefined;
      }
      this._bMonsterTooltips = bShow;
      var oSprites = this.api.datacenter.Sprites.getItems();
      for(var sID in oSprites)
      {
         var oSprite = oSprites[sID];
         if(oSprite instanceof dofus.datacenter.MonsterGroup && !oSprite.hasParent)
         {
            if(bShow)
            {
               this._mcBattlefield.onSpriteRollOver(oSprite.mc);
               this._mcBattlefield.selectSprite(oSprite.id,false);
            }
            else
            {
               this._mcBattlefield.onSpriteRollOut(oSprite.mc);
            }
         }
      }
   }
   // Un drapeau sur chaque sortie de la carte
   function showTriggers()
   {
      if(this.api.datacenter.Game.isFight || getTimer() - this._nLastTriggersTime < dofus.Constants.CLICK_MIN_DELAY)
      {
         return undefined;
      }
      this._nLastTriggersTime = getTimer();
      var oCells = this._mcBattlefield.mapHandler.getCellsData();
      for(var i in oCells)
      {
         var oCell = oCells[i];
         if(oCell.active && (this.isTriggerObject(oCell.layerObject1Num) || this.isTriggerObject(oCell.layerObject2Num)))
         {
            var oEffect = new ank.battlefield.datacenter.VisualEffect();
            oEffect.file = dofus.Constants.CLIPS_PATH + "flag.swf";
            oEffect.bInFrontOfSprite = true;
            oEffect.bTryToBypassContainerColor = true;
            this._mcBattlefield.visualEffectHandler.addEffect(this.api.datacenter.Player.data,oEffect,Number(oCell.num),11,undefined,true);
         }
      }
   }
   function isTriggerObject(nObjectID)
   {
      var i = 0;
      while(i < TRIGGER_OBJECTS.length)
      {
         if(TRIGGER_OBJECTS[i] == nObjectID)
         {
            return true;
         }
         i++;
      }
      return false;
   }
   function end()
   {
      this.showMonsterTooltips(false);
      this.hideSprites(false);
   }
}
