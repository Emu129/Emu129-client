// Icône du bouton de l'avancée : un sablier, dessiné en code comme les autres icônes de la barre du bas.
class dofus.graphics.gapi.ui.seasonprogress.SeasonProgressIcon extends MovieClip
{
   static var GLASS = 16777215;
   static var SAND = 15904556;
   static var INK = 5327420;
   function SeasonProgressIcon()
   {
      super();
      this.lineStyle(1,INK,100);
      this.fillShape([-6,-7,6,-7,1,0,6,7,-6,7,-1,0],GLASS);
      this.lineStyle(undefined);
      this.fillShape([-4,-4,4,-4,0,0],SAND);
      this.fillShape([-4,6.5,4,6.5,0,2.5],SAND);
      this.lineStyle(1,INK,100);
      this.fillShape([-7.5,-9.5,7.5,-9.5,7.5,-7,-7.5,-7],SAND);
      this.fillShape([-7.5,7,7.5,7,7.5,9.5,-7.5,9.5],SAND);
   }
   // aPoints : x, y, x, y…
   function fillShape(aPoints, nColor)
   {
      this.beginFill(nColor,100);
      this.moveTo(aPoints[0],aPoints[1]);
      var i = 2;
      while(i < aPoints.length)
      {
         this.lineTo(aPoints[i],aPoints[i + 1]);
         i += 2;
      }
      this.lineTo(aPoints[0],aPoints[1]);
      this.endFill();
   }
}
