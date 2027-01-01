-- Infinite Track Wyrm Draco [LL]
Duel.LoadScript("rook_maximum5.lua")
local s,id=GetID()
local M=ROKMaximum5
s.MaximumSide="Left"
s.listed_series={0x1568}
function s.initial_effect(c)
 M.common(c,true)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e,tp) return not M.inmode(e:GetHandler()) and M.field(tp) end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.op(e,tp)
 local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
