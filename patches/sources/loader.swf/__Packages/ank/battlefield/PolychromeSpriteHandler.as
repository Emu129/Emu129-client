// Couleurs des équipements polykromes (EMU129-442). Leurs dessins, venus du Retro, demandent la couleur d'une partie du corps
// (tête, corps, bas) ; GlobalSpriteHandler ne connaît que le numéro d'une couleur, et cette partie n'a pas le même d'une classe
// à l'autre. Classe à part : Emu129-client-ruffle réécrit le bytecode de GlobalSpriteHandler (loader-accessories.pl).
class ank.battlefield.PolychromeSpriteHandler extends ank.battlefield.GlobalSpriteHandler
{
   var _oLooks;
   function PolychromeSpriteHandler()
   {
      super();
      this._oLooks = new Object();
      // Dessin du personnage (classe et sexe), couleur de sa tête, de son corps et de son bas, puis ses couleurs d'origine
      this.addLook(10,3,1,2,[0xFA952F,0x406F96,0x9E6124]);
      this.addLook(11,3,1,2,[0xFA952F,0x406F96,0x9E6124]);
      this.addLook(20,2,3,1,[0x3E3C73,0xFFD919,0xFFCE8C]);
      this.addLook(21,2,3,1,[0x3E3C73,0xFFD919,0xFFCE8C]);
      this.addLook(30,3,1,2,[0x675A43,0xB47D01,0xFFFFFF]);
      this.addLook(31,3,1,2,[0x675A43,0xFF910B,0xFFF5DF]);
      this.addLook(40,2,3,1,[0x88532D,0x9F59AA,0xE0E6E9]);
      this.addLook(41,2,3,1,[0x646196,0x646196,0xFFCE8C]);
      this.addLook(50,2,3,1,[0x8A8AAA,0xFFBD10,0x6557A8]);
      this.addLook(51,2,3,1,[0x8A8AAA,0x6557A8,0xFECA50]);
      this.addLook(60,2,3,1,[0x5D75CF,0xF55B24,0xF7F0E3]);
      this.addLook(61,1,3,2,[0xF55B24,0x5D75CF,0xF7F0E3]);
      this.addLook(70,2,3,1,[0xBFAC2B,0x9E6124,0xFFCE8C]);
      this.addLook(71,2,3,1,[0xE7C2D6,0xBFAC2B,0xFFCE8C]);
      this.addLook(80,2,3,1,[0xF40B0B,0xFE7E00,0xFBF4CE]);
      this.addLook(81,2,3,1,[0xF40B0B,0xFE7E00,0xFBF4CE]);
      this.addLook(90,1,2,3,[0xFF910B,0xBFAC2B,0xCA7015]);
      this.addLook(91,1,2,3,[0xFF910B,0xBFAC2B,0xCA7015]);
      this.addLook(100,3,2,1,[0xF8E9CB,0xC48A53,0x88B526]);
      this.addLook(101,1,3,2,[0xA6BC03,0xFFF5DF,0x8E5740]);
      this.addLook(110,2,3,1,[0x9E9354,0xFF9E00,0xFFCE8C]);
      this.addLook(111,2,3,1,[0x9E9354,0xFF9E00,0xFFCE8C]);
      this.addLook(120,1,3,2,[0xB0351C,0xF2C56A,0x3A3D21]);
      this.addLook(121,1,3,2,[0xCD3D20,0xF2C56A,0xCD3D20]);
      // Autres apparences du Retro : sans couleurs d'origine connues, l'équipement garde alors les siennes
      this.addLook(1264,1,3,2,[]);
      this.addLook(7030,1,3,2,[]);
      this.addLook(7031,1,3,2,[]);
      this.addLook(8010,1,3,2,[]);
      this.addLook(8011,1,3,2,[]);
   }
   function addLook(nGfxID, nHead, nBody, nBottom, aDefaults)
   {
      this._oLooks[nGfxID] = {head:nHead,body:nBody,bottom:nBottom,defaults:aDefaults};
   }
   // Appelées par les dessins des équipements
   function applyHeadColor(mc)
   {
      this.applyPartColor(mc,"head");
   }
   function applyBodyColor(mc)
   {
      this.applyPartColor(mc,"body");
   }
   function applyBottomColor(mc)
   {
      this.applyPartColor(mc,"bottom");
   }
   function applyPartColor(mc, sPart)
   {
      var oData = this.getSpriteData(mc);
      var oLook = this._oLooks[this.getLookID(oData)];
      if(oLook == undefined)
      {
         return undefined;
      }
      var nZone = oLook[sPart];
      var nColor = oData["color" + nZone];
      if(nColor == undefined || nColor == -1)
      {
         nColor = oLook.defaults[nZone - 1];
      }
      if(nColor == undefined)
      {
         return undefined;
      }
      new Color(mc).setTransform({ra:0,rb:nColor >> 16 & 0xFF,ga:0,gb:nColor >> 8 & 0xFF,ba:0,bb:nColor & 0xFF,aa:100,ab:0});
   }
   // Les aperçus n'ont pas toujours le numéro du dessin, seulement son fichier : « clips/sprites/60.swf »
   function getLookID(oData)
   {
      if(oData.gfxID != undefined)
      {
         return oData.gfxID;
      }
      return oData.gfxFile.split("/").pop().split(".")[0];
   }
}
