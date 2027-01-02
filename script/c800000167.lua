--Pursuer of Justice - Lute the Prodigy
Duel.LoadScript("poj-utility.lua")
local s,id=GetID()
local p=POJ
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD);e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CANNOT_NEGATE)
 e1:SetRange(LOCATION_MZONE);e1:SetTargetRange(1,0);e1:SetTarget(s.splimit);c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0));e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_REMOVE)
 e2:SetType(EFFECT_TYPE_QUICK_O);e2:SetCode(EVENT_FREE_CHAIN);e2:SetRange(LOCATION_HAND)
 e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E);e2:SetCountLimit(1,id)
 e2:SetCondition(function(e,tp) return Duel.IsTurnPlayer(1-tp) end);e2:SetCost(s.cost);e2:SetTarget(s.tg);e2:SetOperation(s.op);c:RegisterEffect(e2)
end
s.listed_names={800000157,800000154,800000163,800000161,800000164}
s.listed_series={0x816,0x5510}
function s.splimit(e,c) return not c:IsSetCard(0x816) end
function s.stone(c,e,tp)
 if not c:IsSetCard(0x5510) or not c:IsAbleToRemoveAsCost() then return false end
 local code=c:GetCode()
 if code==800000157 then return p.canrit(e,tp,true)
 elseif code==800000163 then return p.canfusion(e,tp)
 elseif code==800000161 then return p.cansynchro(e,tp)
 elseif code==800000164 then return p.canlink(e,tp) end
 return false
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(s.stone,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,s.stone,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 e:SetLabel(tc:GetCode());Duel.Remove(Group.FromCards(c,tc),POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA)
end
function s.op(e,tp)
 local code=e:GetLabel()
 if code==800000157 then p.ritual(e,tp,true)
 elseif code==800000163 then p.fusion(e,tp)
 elseif code==800000161 then p.synchro(e,tp)
 elseif code==800000164 then p.link(e,tp) end
end
