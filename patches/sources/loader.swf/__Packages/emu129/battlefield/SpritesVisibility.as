// Ce que les optimisations du Retro (EMU129-136) et les touches de la carte (EMU129-150) cachent
class emu129.battlefield.SpritesVisibility
{
   var _mcBattlefield;
   function SpritesVisibility(mcBattlefield)
   {
      this._mcBattlefield = mcBattlefield;
   }
   function get api()
   {
      return this._mcBattlefield.api;
   }
   function refreshAll()
   {
      this.refreshSprites();
      this.refreshFighters();
      this.refreshTimeline();
   }
   function applyTo(oSprite)
   {
      oSprite.isOptimizedOut = this.isOptimizedOut(oSprite);
      if(oSprite.isOptimizedOut)
      {
         oSprite.mc.setVisible(false);
      }
   }
   function refreshSprites()
   {
      var oSprites = this.api.datacenter.Sprites.getItems();
      for(var sID in oSprites)
      {
         var oSprite = oSprites[sID];
         // Seuls les personnages dont l'état change sont touchés : les autres peuvent être cachés pour une autre raison
         var bOptimizedOut = this.isOptimizedOut(oSprite);
         if(bOptimizedOut != (oSprite.isOptimizedOut == true))
         {
            oSprite.isOptimizedOut = bOptimizedOut;
            oSprite.mc.setVisible(!bOptimizedOut);
         }
      }
   }
   function refreshFighters()
   {
      if(!this.api.datacenter.Game.isRunning)
      {
         return undefined;
      }
      // Même masquage que le bouton de combat : les cercles d'équipe restent visibles
      if(this.api.datacenter.Basics.gfx_isSpritesHidden || this.api.kernel.OptionsManager.isOptimized("AntiLagHideSpritesFight"))
      {
         this._mcBattlefield.spriteHandler.maskAllSprites();
      }
      else
      {
         this._mcBattlefield.spriteHandler.unmaskAllSprites();
      }
   }
   function refreshTimeline()
   {
      this.api.ui.getUIComponent("Timeline")._visible = !this.api.kernel.OptionsManager.isOptimized("AntiLagHideTimeline");
   }
   function isOptimizedOut(oSprite)
   {
      // Hors combat, comme dans Dofus Retro : derrière une grande fenêtre, ou en arrière-plan selon les options
      if(oSprite == undefined || (this.api.datacenter.Game.isFight || oSprite.id == this.api.datacenter.Player.ID))
      {
         return false;
      }
      var oOptions = this.api.kernel.OptionsManager;
      if(oSprite.linkedParent != undefined)
      {
         return this.isOptimizedOut(oSprite.linkedParent) || oSprite instanceof dofus.datacenter.MonsterGroup && oOptions.isOptimized("AntiLagHideChildMonsters");
      }
      var bMapHidden = this._mcBattlefield.mapPreview.areSpritesHidden || this.api.ui.isScreenCovered() && oOptions.getOption("HideSpritesUIFullscreen");
      if(oSprite instanceof dofus.datacenter.OfflineCharacter)
      {
         return bMapHidden || oOptions.isOptimized("AntiLagHideMerchants");
      }
      if(oSprite instanceof dofus.datacenter.Character)
      {
         return bMapHidden || oOptions.isOptimized("AntiLagHideSpritesExceptPartyMembers") && !this.isPartyMember(oSprite.id);
      }
      return bMapHidden && (oSprite instanceof dofus.datacenter.MonsterGroup || oSprite instanceof dofus.datacenter.PrismSprite);
   }
   function isPartyMember(sID)
   {
      var oMember = this.api.ui.getUIComponent("Party").getMember(sID);
      return oMember != undefined && oMember != null;
   }
   function isHiddenAnimation(sAnimation)
   {
      if(!this.api.datacenter.Game.isFight)
      {
         return false;
      }
      switch(String(sAnimation).toLowerCase())
      {
         case "hit":
            return this.api.kernel.OptionsManager.isOptimized("AntiLagHideHit");
         case "die":
            return this.api.kernel.OptionsManager.isOptimized("AntiLagHideDie");
         default:
            return false;
      }
   }
}
