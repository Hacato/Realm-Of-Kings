local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_names={93920745,41255165};s.listed_series={P.SET}
function s.initial_effect(c)
 Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_AQUA),1,1,Synchro.NonTuner(nil),1,99);c:EnableReviveLimit()
 for i=1,2 do
  local mon=i==1;local code=mon and 93920745 or 41255165
  local function cf(tc) return tc:IsCode(code) and tc:IsAbleToRemoveAsCost() and (not tc:IsLocation(LOCATION_MZONE|LOCATION_SZONE) or tc:IsFaceup()) end
  local tg,op=P.target(function(tc) return (mon and tc:IsMonster() or not mon and tc:IsSpellTrap()) and tc:IsAbleToHand() end,mon and LOCATION_MZONE or 0,mon and LOCATION_MZONE or LOCATION_SZONE|LOCATION_FZONE,1,2,CATEGORY_TOHAND,P.bounce,HINTMSG_RTOHAND)
  P.effect(c,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,i-1,id,tg,op,function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and (mon and re:IsMonsterEffect() or not mon and re:IsActiveType(TYPE_SPELL|TYPE_TRAP)) end,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(cf,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil) end
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,cf,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
  end,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
 end
 local tg,op=P.search(function(tc) return P.mon(tc) and tc:IsAbleToHand() end,LOCATION_DECK|LOCATION_GRAVE)
 P.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_PHASE|PHASE_STANDBY,LOCATION_MZONE,2,true,tg,op,function(e,tp) return Duel.IsTurnPlayer(1-tp) end,nil,CATEGORY_TOHAND)
end
