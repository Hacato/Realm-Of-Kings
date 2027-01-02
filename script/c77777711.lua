local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendlevels(c)
 local tg,op=W.search(W.rum,LOCATION_DECK)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,id,tg,op,nil,nil,CATEGORY_TOHAND)
 local function f1(tc) return tc:IsFaceup() and tc:IsXyzMonster() and tc:IsAbleToHand() end
 local tg2=function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingTarget(f1,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND);local g=Duel.SelectTarget(tp,f1,tp,LOCATION_MZONE,0,1,1,nil);Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND);local g2=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil);g:Merge(g2);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
 end
 local op2=function(e,tp) local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end end
 local e=W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,nil,{id,1},tg2,op2,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 local e2=e:Clone();e2:SetCode(EVENT_TO_DECK);e2:SetCondition(function(e) return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() end);c:RegisterEffect(e2)
end
