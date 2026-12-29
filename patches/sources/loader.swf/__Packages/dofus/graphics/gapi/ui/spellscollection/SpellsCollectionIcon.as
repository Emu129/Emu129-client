// Icône du bouton de la collection de sorts : un parchemin, dessiné en code comme les autres icônes de la barre du bas.
class dofus.graphics.gapi.ui.spellscollection.SpellsCollectionIcon extends MovieClip
{
   static var LIGHT = 16777215;
   static var SHADE = 13419170;
   static var INK = 5327420;
   function SpellsCollectionIcon()
   {
      super();
      this.lineStyle(0,INK,60);
      this.fillBox(-6,-6,12,12,LIGHT);
      this.fillBox(-8,-9,16,4,SHADE);
      this.fillBox(-8,5,16,4,SHADE);
      this.lineStyle(1.5,INK,100);
      this.moveTo(-3.5,-2);
      this.lineTo(3.5,-2);
      this.moveTo(-3.5,1.5);
      this.lineTo(1.5,1.5);
   }
   function fillBox(nX, nY, nWidth, nHeight, nColor)
   {
      this.beginFill(nColor,100);
      this.moveTo(nX,nY);
      this.lineTo(nX + nWidth,nY);
      this.lineTo(nX + nWidth,nY + nHeight);
      this.lineTo(nX,nY + nHeight);
      this.lineTo(nX,nY);
      this.endFill();
   }
}
