local s,id=GetID()
s.listed_names={97642679,210644007}
function s.initial_effect(c)
 Ritual.AddProcEqual(c,s.ritualfil,nil,nil,s.extra,s.extraop)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EFFECT_DESTROY_REPLACE) e:SetRange(LOCATION_GRAVE)
 e:SetTarget(s.reptg) e:SetValue(s.repval) e:SetOperation(s.repop)
 c:RegisterEffect(e)
end
function s.ritualfil(c) return c:IsRace(RACE_FIEND) and c:IsLevel(8) and c:IsRitualMonster() end
function s.mfilter(c)
 return c:HasLevel() and c:IsRace(RACE_FIEND) and c:IsNonEffectMonster() and c:IsAbleToGraveAsCost()
end
function s.extra(e,tp) return Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_DECK,0,nil) end
function s.extraop(mg,e,tp,eg,ep,ev,re,r,rp,tc)
 local deck=mg:Filter(Card.IsLocation,nil,LOCATION_DECK)
 mg:Sub(deck)
 if #mg>0 then Duel.ReleaseRitualMaterial(mg) end
 if #deck>0 then Duel.SendtoGrave(deck,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) end
end
function s.repfilter(c,tp)
 return c:IsFaceup() and c:IsCode(97642679,210644007) and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
  and not c:IsReason(REASON_REPLACE) and c:IsReason(REASON_EFFECT|REASON_BATTLE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
 return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function s.repval(e,c) return s.repfilter(c,e:GetHandlerPlayer()) end
function s.repop(e,tp) Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT) end
