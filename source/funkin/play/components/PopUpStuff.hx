
package funkin.play.components;

import flixel.text.FlxText;
import flixel.FlxBasic;
import flixel.util.FlxColor;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.tweens.FlxTween;
import funkin.graphics.FunkinSprite;
import funkin.util.EaseUtil;
import funkin.play.notes.notestyle.NoteStyle;

@:nullSafety
class PopUpStuff extends FlxTypedGroup<FlxBasic>
{
  var noteStyle:NoteStyle;

  var offsets:Array<Int> = [0, 0];

  // Keeps track of the currently displayed timing text.
  var activeTimingText:Null<FlxText> = null;

  override public function new(noteStyle:NoteStyle)
  {
    super();
    this.noteStyle = noteStyle;
  }

  public function displayRating(daRating:Null<String>, hitDiff:Float = 0):Void
  {
    if (daRating == null) daRating = "good";

    var rating:Null<FunkinSprite> = noteStyle.buildJudgementSprite(daRating);
    if (rating == null) return;

    rating.zIndex = 1000;

    rating.x = (FlxG.width * 0.474);
    rating.x -= rating.width / 2;
    rating.y = (FlxG.camera.height * 0.45 - 60);
    rating.y -= rating.height / 2;

    rating.x += offsets[0];
    rating.y += offsets[1];

    var styleOffsets = noteStyle.getJudgementSpriteOffsets(daRating);
    rating.x += styleOffsets[0];
    rating.y += styleOffsets[1];

    rating.acceleration.y = 550;
    rating.velocity.y -= FlxG.random.int(140, 175);
    rating.velocity.x -= FlxG.random.int(0, 10);

    rating.graphic.destroyOnNoUse = false;

    add(rating);

    // Remove the previous timing text immediately.
    if (activeTimingText != null)
    {
      remove(activeTimingText, true);
      activeTimingText.destroy();
      activeTimingText = null;
    }

    // Choose the timing text colour based on judgement.
    var timingColor:FlxColor = switch (daRating)
    {
      case 'sick': FlxColor.BLUE;
      case 'good': FlxColor.GREEN;
      case 'bad': FlxColor.RED;
      case 'shit': FlxColor.GRAY;
      default: FlxColor.WHITE;
    };

    // Create the timing text.
    var timingText:FlxText = new FlxText(
      0,
      rating.y + rating.height + 2,
      150,
      '${hitDiff > 0 ? "+" : ""}${Std.int(Math.round(hitDiff))}ms',
      20
    );

    timingText.setFormat(
      null,
      20,
      timingColor,
      CENTER,
      FlxTextBorderStyle.OUTLINE,
      FlxColor.BLACK
    );

    timingText.x = rating.x + (rating.width - timingText.width) / 2;
    timingText.zIndex = 1002;

    timingText.acceleration.y = 550;
    timingText.velocity.y = rating.velocity.y;
    timingText.velocity.x = rating.velocity.x;

    activeTimingText = timingText;
    add(timingText);

    var fadeEase = noteStyle.isJudgementSpritePixel(daRating) ? EaseUtil.stepped(2) : null;

    // Fade timing text out quickly.
    FlxTween.tween(timingText, {alpha: 0}, 0.25, {
      onComplete: function(tween:FlxTween)
      {
        remove(timingText, true);
        timingText.destroy();

        if (activeTimingText == timingText)
          activeTimingText = null;
      },
      ease: fadeEase
    });

    // Existing judgement fade.
    FlxTween.tween(rating, {alpha: 0}, 0.2, {
      onComplete: function(tween:FlxTween)
      {
        remove(rating, true);
        rating.destroy();
      },
      startDelay: Conductor.instance.beatLengthMs * 0.001,
      ease: fadeEase
    });
  }

  public function displayCombo(combo:Int = 0):Void
  {
    var seperatedScore:Array<Int> = [];
    var tempCombo:Int = combo;

    while (tempCombo != 0)
    {
      seperatedScore.push(tempCombo % 10);
      tempCombo = Std.int(tempCombo / 10);
    }

    while (seperatedScore.length < 3)
      seperatedScore.push(0);

    var daLoop:Int = 1;

    for (digit in seperatedScore)
    {
      var numScore:Null<FunkinSprite> = noteStyle.buildComboNumSprite(digit);
      if (numScore == null) continue;

      numScore.x = (FlxG.width * 0.507) - (36 * daLoop) - 65;
      numScore.y = (FlxG.camera.height * 0.44);

      numScore.x += offsets[0];
      numScore.y += offsets[1];

      var styleOffsets = noteStyle.getComboNumSpriteOffsets(digit);
      numScore.x += styleOffsets[0];
      numScore.y += styleOffsets[1];

      numScore.acceleration.y = FlxG.random.int(250, 300);
      numScore.velocity.y -= FlxG.random.int(130, 150);
      numScore.velocity.x = FlxG.random.float(-5, 5);

      numScore.graphic.destroyOnNoUse = false;

      add(numScore);

      var fadeEase = noteStyle.isComboNumSpritePixel(digit) ? EaseUtil.stepped(2) : null;

      FlxTween.tween(numScore, {alpha: 0}, 0.2, {
        onComplete: function(tween:FlxTween)
        {
          remove(numScore, true);
          numScore.destroy();
        },
        startDelay: Conductor.instance.beatLengthMs * 0.002,
        ease: fadeEase
      });

      daLoop++;
    }
  }
}
