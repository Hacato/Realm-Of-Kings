local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET};s.listed_names={2009000023}
function s.initial_effect(c)
 B.ritbase(c);B.reveal_search(c,id,2009000023)
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end;Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,B.notown,nil,CATEGORY_DRAW,EFFECT_FLAG_DELAY)
 local f=function(tc) return tc:IsFaceup() and tc:IsAbleToHand() end
 B.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,2,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and f(chkc) end
  if chk==0 then return c:IsAbleToHand() and Duel.IsExistingTarget(f,tp,0,LOCATION_MZONE,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND);local g=Duel.SelectTarget(tp,f,tp,0,LOCATION_MZONE,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g+c,2,0,0)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) then Duel.SendtoHand(Group.FromCards(c,tc),nil,REASON_EFFECT) end
 end,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
end
