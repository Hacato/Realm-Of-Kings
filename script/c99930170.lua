-- Original card design by XyLeS09, OTNN-017
local s,id=GetID()
Duel.LoadScript("otnn_2021.lua")
local T=OTNN2021
s.listed_series={T.SET}
function s.initial_effect(c)
 T.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_CHAINING,nil,0,nil,nil,function(e,tp,eg,ep,ev,re,r,rp)
  local rc=re:GetHandler()
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);ef:SetCode(EVENT_TO_GRAVE);ef:SetReset(RESET_PHASE|PHASE_END);ef:SetLabelObject(rc);ef:SetCondition(function(e,tp,eg) return Duel.GetFlagEffect(tp,id)==0 and eg:IsContains(e:GetLabelObject()) end);ef:SetOperation(function(e,tp,eg)
   local tc=e:GetLabelObject();if tc:IsLocation(LOCATION_GRAVE) and tc:IsAbleToHand() and not tc:IsHasEffect(EFFECT_NECRO_VALLEY) then
    if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1);e:Reset() end
   end
  end);Duel.RegisterEffect(ef,tp)
  local e2=Effect.CreateEffect(c);e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e2:SetCode(EVENT_CHAINING);e2:SetReset(RESET_PHASE|PHASE_END);e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==tp and re:IsMonsterEffect() and re:GetHandler():IsSetCard(T.SET) and re:GetHandler():IsXyzMonster() end);e2:SetOperation(function(e,tp) Duel.SetChainLimit(function(_,rp,p) return rp==p end) end);Duel.RegisterEffect(e2,tp)
 end,function(e,tp,eg,ep,ev,re,r,rp) return rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellEffect() and re:GetHandler():IsSetCard(T.SET) and not re:GetHandler():IsCode(id) end,nil,CATEGORY_TOHAND)
 local f=function(tc) return T.xyz(tc) and tc:GetOverlayCount()>0 end
 T.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,1) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
  local n=tc:GetOverlayCount();if n<=0 then return end
  local removed=tc:RemoveOverlayCard(tp,n,n,REASON_EFFECT)
  if not removed or tc:GetOverlayCount()==n then return end
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_CHANGE_RANK);ef:SetValue(5);ef:SetReset(T.RESET|RESET_PHASE|PHASE_END);tc:RegisterEffect(ef)
  if tc:GetRank()==5 then Duel.Draw(tp,math.min(2,n-tc:GetOverlayCount()),REASON_EFFECT) end
 end,nil,Cost.SelfBanish,CATEGORY_DRAW,EFFECT_FLAG_CARD_TARGET)
end
