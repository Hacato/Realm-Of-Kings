--Psybernated Girl Anna
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 p.effect(c,1,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,{id,0},CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET,function(e) return p.other(e:GetHandler(),false) end,nil,s.ptg,s.pop)
 p.effect(c,0,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_HAND,{id,1},CATEGORY_SPECIAL_SUMMON|CATEGORY_ATKCHANGE,EFFECT_FLAG_DELAY,s.con,nil,p.selft,s.hop)
 p.effect(c,0,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,{id,2},CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,nil,p.selft,p.selfop)
end
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chk==0 and not chkc and not p.selft(e,tp,eg,ep,ev,re,r,rp,0) then return false end
 return p.recovertg()(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
end
function s.pop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
  Duel.ConfirmCards(1-tp,tc);Duel.BreakEffect();p.selfop(e,tp,eg,ep,ev,re,r,rp)
 end
end
function s.con(e,tp,eg)
 return eg:IsExists(function(c) return p.face(c) and c:IsSummonPlayer(tp) end,1,nil)
end
function s.hop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==1 then
  for tc in aux.Next(eg) do
   if tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and p.mon(tc) and tc:IsSummonPlayer(tp) then
    local e1=Effect.CreateEffect(c);e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(EFFECT_UPDATE_ATTACK);e1:SetValue(400);e1:SetReset(RESET_EVENT|RESETS_STANDARD);tc:RegisterEffect(e1)
   end
  end
 end
end
