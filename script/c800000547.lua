--Demolition Dust Storm
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_HANDES|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
s.listed_series={0x801}
function s.high(c,tp) return c:IsControler(1-tp) and c:IsFaceup() and c:HasLevel() and c:IsLevelAbove(7) end
function s.con(e,tp,eg)
 return eg:IsExists(s.high,1,nil,tp) and not Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and not c:IsRace(RACE_WYRM) end,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,0x801),tp,LOCATION_MZONE,0,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
 Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,1-tp,1)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,2,PLAYER_ALL,LOCATION_SZONE)
end
function s.stfilter(c) return c:IsDestructable() and not c:IsLocation(LOCATION_FZONE) end
function s.op(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g==0 then return end
 if Duel.SendtoGrave(g:RandomSelect(1-tp,1),REASON_EFFECT|REASON_DISCARD)==0 then return end
 local c=e:GetHandler()
 if not Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_SZONE,0,1,c) or not Duel.IsExistingMatchingCard(s.stfilter,tp,0,LOCATION_SZONE,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local a=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_SZONE,0,1,1,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local b=Duel.SelectMatchingCard(tp,s.stfilter,tp,0,LOCATION_SZONE,1,1,nil)
 if #a==1 and #b==1 then a:Merge(b);Duel.Destroy(a,REASON_EFFECT) end
end
