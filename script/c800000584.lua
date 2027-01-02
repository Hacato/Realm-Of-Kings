--Scareclaw Marwood
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetRange(LOCATION_HAND) e:SetCountLimit(1,{id,0},EFFECT_COUNT_CODE_OATH)
 e:SetValue(s.hspval) c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c) e1:SetDescription(aux.Stringid(id,0)) e1:SetCategory(CATEGORY_TOHAND|CATEGORY_DRAW)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e1:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e1:SetCode(EVENT_SUMMON_SUCCESS) e1:SetCountLimit(1,{id,1}) e1:SetTarget(s.tg) e1:SetOperation(s.op) c:RegisterEffect(e1)
 local e2=e1:Clone() e2:SetCode(EVENT_SPSUMMON_SUCCESS) c:RegisterEffect(e2)
end
s.listed_series={SET_SCARECLAW}
function s.hspval(e,c)
 local zone=0 local tp=c:GetControler()
 for tc in Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsSetCard,SET_SCARECLAW),tp,LOCATION_MZONE,0,nil):Iter() do
  local lr=tc:IsInMainMZone() and 1 or 0
  zone=zone|tc:GetColumnZone(LOCATION_MZONE,lr,lr,tp)
 end
 return 0,zone&ZONES_MMZ
end
function s.th(c) return c:IsSetCard(SET_SCARECLAW) and c:IsSpellTrap() and c:IsAbleToHand() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and s.th(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.th,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
 local g=Duel.SelectTarget(tp,s.th,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0) Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,tc)
 if Duel.GetMatchingGroupCount(Card.IsDefensePos,tp,LOCATION_MZONE,LOCATION_MZONE,nil)>=3 and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect() Duel.Draw(tp,1,REASON_EFFECT)
 end
end
