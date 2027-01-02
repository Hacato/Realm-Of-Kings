-- Fire & Water Dragon — source restoration
local s,id=GetID()
Duel.LoadScript("legacy-chemicals-copy.lua")
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,210385304,85066822)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e1:SetCode(EFFECT_SPSUMMON_CONDITION)
 e1:SetValue(aux.fuslimit)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetValue(function(e,te) return te:IsMonsterEffect() and te:GetHandler()~=e:GetHandler() end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetCode(EFFECT_CHANGE_DAMAGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e3:SetTargetRange(0,1)
 e3:SetValue(function(e,re,val,r,rp,rc) if (r&REASON_EFFECT)~=0 then return val*2 else return val end end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_BATTLE_DESTROYING)
 e4:SetCondition(aux.bdocon)
 e4:SetCost(s.cost)
 e4:SetTarget(s.target)
 e4:SetOperation(s.operation)
 c:RegisterEffect(e4)
end
s.listed_names={210385304,85066822}
s.listed_series={SET_BONDING}
function s.copfilter(c,e,tp)
 return c:IsAbleToGraveAsCost() and ChemicalCopy.CanApply(c,e,tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.copfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.copfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
 if not tc then return end
 if Duel.SendtoGrave(tc,REASON_COST)>0 and tc:IsLocation(LOCATION_GRAVE) then e:SetLabelObject(tc) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
end
function s.operation(e,tp)
 local tc=e:GetLabelObject()
 if tc then ChemicalCopy.Apply(tc,e,tp) end
end
