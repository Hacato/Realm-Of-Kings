--Kosmic Angel
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_DRAW)
 e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCondition(s.con)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(1)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008}
function s.con(e,tp,eg,ep)
 return ep==tp and Duel.IsTurnPlayer(tp) and Duel.IsPhase(PHASE_DRAW)
end
function s.filter(c,e,tp)
 return c:IsLocation(LOCATION_HAND) and c:IsSetCard(0x9008) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return eg:IsExists(s.filter,1,nil,e,tp) end
 local g=eg:Filter(s.filter,nil,e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 Duel.ConfirmCards(1-tp,tc)
 e:SetLabelObject(tc)
 tc:CreateEffectRelation(e)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetLabelObject(),1,0,LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp)
 local tc=e:GetLabelObject()
 if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
  Duel.BreakEffect()
  Duel.Draw(tp,1,REASON_EFFECT)
 end
end
