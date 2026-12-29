--Psyber-Evacuation
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 local e=p.effect(c,0,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_SEARCH,nil,nil,nil,s.tg,s.op)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
function s.sp(c,e,tp,code) return p.spfilter_any(c,e,tp) and not c:IsCode(code) end
function s.th(c,code) return p.mon(c) and c:IsCode(code) and c:IsAbleToHand() end
function s.rm(c,e,tp)
 return p.rmv(c) and Duel.GetMZoneCount(tp,c)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetCode()) and Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rm,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local tc=Duel.SelectMatchingCard(tp,s.rm,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
 if not tc then return end
 local code=tc:GetCode()
 if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sc=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_DECK,0,1,1,nil,e,tp,code):GetFirst()
 if not sc or Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 sc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 local e1=Effect.CreateEffect(e:GetHandler());e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e1:SetCode(EVENT_PHASE|PHASE_END);e1:SetCountLimit(1);e1:SetReset(RESET_PHASE|PHASE_END);e1:SetLabelObject(sc);e1:SetOperation(function(e)
  local tc=e:GetLabelObject();if tc:IsLocation(LOCATION_MZONE) and tc:GetFlagEffect(id)>0 then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end
 end);Duel.RegisterEffect(e1,tp)
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK,0,1,1,nil,code)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
