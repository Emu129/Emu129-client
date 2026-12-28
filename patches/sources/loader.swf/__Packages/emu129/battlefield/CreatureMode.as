// Mode créature du Retro (EMU129-137) : une silhouette simple par sorte de combattant, sans monture
class emu129.battlefield.CreatureMode
{
   static var CREATURE_GFX = "900";
   static var BOSS_CREATURE_GFX = "901";
   static var ALLIED_SUMMON_CREATURE_GFX = "902";
   static var ENEMY_SUMMON_CREATURE_GFX = "903";
   static var CAWOTTE_CREATURE_GFX = "904";
   static var TREE_CREATURE_GFX = "905";
   static var CAWOTTE_GFX = 1277;
   static var TREE_GFX = 1183;
   var _mcBattlefield;
   function CreatureMode(mcBattlefield)
   {
      this._mcBattlefield = mcBattlefield;
   }
   function get api()
   {
      return this._mcBattlefield.api;
   }
   function refresh()
   {
      var oSprites = this.api.datacenter.Sprites.getItems();
      for(var sID in oSprites)
      {
         this.applyTo(oSprites[sID]);
      }
   }
   function applyTo(oSprite)
   {
      if(oSprite == undefined || (oSprite.isClear || oSprite.LP == undefined))
      {
         return undefined;
      }
      if(this.api.datacenter.Game.isCreatureMode == true)
      {
         this.showCreature(oSprite);
      }
      else
      {
         this.showNormalLook(oSprite);
      }
   }
   function showCreature(oSprite)
   {
      if(oSprite.creatureModeFile != undefined)
      {
         return undefined;
      }
      oSprite.creatureModeFile = this.getCreatureFile(oSprite);
      oSprite.normalGfxFile = oSprite.gfxFile;
      oSprite.normalMount = oSprite.mount;
      oSprite.mount = undefined;
      this._mcBattlefield.setSpriteGfx(oSprite.id,oSprite.creatureModeFile);
   }
   function showNormalLook(oSprite)
   {
      if(oSprite.creatureModeFile == undefined)
      {
         return undefined;
      }
      oSprite.mount = oSprite.normalMount;
      // Un sort a pu changer son apparence entre-temps : elle est gardée
      if(oSprite.gfxFile == oSprite.creatureModeFile)
      {
         this._mcBattlefield.setSpriteGfx(oSprite.id,oSprite.normalGfxFile);
      }
      delete oSprite.creatureModeFile;
      delete oSprite.normalGfxFile;
      delete oSprite.normalMount;
   }
   function getCreatureFile(oSprite)
   {
      return dofus.Constants.CLIPS_PERSOS_PATH + this.getCreatureGfx(oSprite) + ".swf";
   }
   function getCreatureGfx(oSprite)
   {
      if(oSprite instanceof dofus.datacenter.Character)
      {
         return oSprite.Guild + "2";
      }
      if(oSprite instanceof dofus.datacenter.TaxCollector || (oSprite instanceof dofus.datacenter.PrismSprite || this.api.lang.getMonstersText(oSprite._nNameID).d))
      {
         return BOSS_CREATURE_GFX;
      }
      if(oSprite.gfxID == CAWOTTE_GFX)
      {
         return CAWOTTE_CREATURE_GFX;
      }
      if(oSprite.gfxID == TREE_GFX)
      {
         return TREE_CREATURE_GFX;
      }
      if(oSprite.isSummoned)
      {
         return oSprite.Team != this.api.datacenter.Player.data.Team ? ENEMY_SUMMON_CREATURE_GFX : ALLIED_SUMMON_CREATURE_GFX;
      }
      return CREATURE_GFX;
   }
}
