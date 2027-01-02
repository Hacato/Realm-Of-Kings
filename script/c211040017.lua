--Salesman 7's Ring of Fortune
local s,id=GetID()
function s.initial_effect(c)
 aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsCode,211040008))
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_TOSS_COIN_NEGATE)
 e3:SetRange(LOCATION_SZONE)
 e3:SetCondition(s.nodisablecond)
 e3:SetOperation(s.choose)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_CANNOT_DISABLE)
 e4:SetCondition(s.nodisablecond)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_FIELD)
 e5:SetRange(LOCATION_SZONE)
 e5:SetCode(EFFECT_CANNOT_DISEFFECT)
 e5:SetValue(function(e,ct) local te=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT) return s.nodisablecond(e) and te and te:GetHandler()==e:GetHandler() end)
 c:RegisterEffect(e5)
end
s.listed_names={211040008}
function s.nodisablecond(e)
 local ec=e:GetHandler():GetEquipTarget()
 return ec and ec:IsCode(211040008)
end
function s.choose(e,tp,eg,ep,ev,re,r,rp)
 if not s.nodisablecond(e) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local res={}
 for i=1,ev do res[i]=Duel.AnnounceCoin(tp,aux.Stringid(id,0)) end
 Duel.SetCoinResult(table.unpack(res))
end
